import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/audio/import_run.dart';
import '../core/audio/sound_recorder.dart';
import '../core/audio/wav.dart';
import '../core/ports/audio_decoder.dart';
import '../core/ports/gateways.dart';
import '../core/ports/mic_source.dart';
import '../core/ports/stores.dart';
import '../core/protocol/protocol_constants.dart';
import '../data/sound_repository.dart';
import 'session_audio.dart';
import 'wav_converter.dart';

enum SoundProblem {
  unsupported,
  broken,
  empty,
  tooLong,
  tooBig,
  unreadable,
  storageFull,
  recordingTooShort,
  micDenied,
  micBusy,
}

/// Recording, importing and playing the user's own sounds.
class SoundLibrary extends ChangeNotifier {
  SoundLibrary({
    required this.repository,
    required this.files,
    required this.convert,
    required this.decoder,
    required SessionAudio audio,
  }) : _audio = audio {
    recorder = SoundRecorder(
      microphone: audio.microphone,
      onChange: notifyListeners,
      onEnd: _recorded,
    );
    repository.addListener(notifyListeners);
    audio.addListener(notifyListeners);
  }

  static const _maxNameLength = 60;

  /// Share of the bar for decoding, the rest is for converting.
  static const _decodingShare = .6;

  final SoundRepository repository;
  final FilePickerGateway files;
  final WavConverter convert;
  final AudioDecoder decoder;
  final SessionAudio _audio;
  late final SoundRecorder recorder;

  /// What went wrong last. Any new action clears it.
  SoundProblem? problem;

  /// Also while the user is still looking for a file.
  bool isImporting = false;

  /// The picked file, until it is converted or stopped.
  ImportRun? get running => _running;
  ImportRun? _running;
  String _recordingName = '';

  List<Sound> get sounds => repository.value;
  String? get playingId => _audio.controller.playing as String?;
  Duration get remaining => _audio.controller.remaining;

  Future<void> load() => _guard(repository.load);

  /// Lets the user pick an audio file. Does nothing when they cancel.
  Future<void> importFile() async {
    if (isImporting) return;
    isImporting = true;
    await _guard(() async {
      final file = await files.pickSound();
      if (file == null || _isDisposed) return;
      if (file.size > SoundLimits.maxImportBytes) {
        throw const WavException(WavProblem.tooBig);
      }
      final run = _running = ImportRun(
        cleanName(file.name),
        onChange: notifyListeners,
      );
      notifyListeners();
      try {
        final pcm = await run.unlessCancelled(_convert(file, run));
        _running = null;
        await repository.add(run.name, pcm);
      } on ImportCancelled {
        // Wanted by the user.
      } finally {
        _running = null;
      }
    });
    isImporting = false;
    if (!_isDisposed) notifyListeners();
  }

  void cancelImport() => _running?.cancel();

  /// WAV is read by the app itself. Everything else, also unusual kinds of
  /// WAV, goes through the decoders of the phone first.
  Future<Uint8List> _convert(PickedFile file, ImportRun run) async {
    final bytes = await file.read();
    if (run.isCancelled) throw const ImportCancelled();
    if (bytes.length > SoundLimits.maxImportBytes) {
      throw const WavException(WavProblem.tooBig);
    }
    if (isWav(bytes)) {
      try {
        return await convert(bytes, run);
      } on WavException catch (error) {
        if (error.problem != WavProblem.unsupported) rethrow;
      }
    }
    run.startPart(_decodingShare);
    final wav = await decoder.decode(bytes, run, limit: SoundLimits.maxImport);
    run.startPart(1);
    return convert(wav, run);
  }

  /// File name without its ending, as a name for people.
  static String cleanName(String fileName) {
    final name = fileName
        .replaceFirst(RegExp(r'\.\w{1,5}$'), '')
        .replaceAll(RegExp(r'[\s_]+'), ' ')
        .trim();
    if (name.isEmpty) return fileName;
    return name.length > _maxNameLength
        ? name.substring(0, _maxNameLength)
        : name;
  }

  /// The robot must not play into the recording.
  void startRecording(String name) {
    _audio.stop();
    problem = null;
    _recordingName = name;
    recorder.start();
  }

  Future<void> rename(Sound sound, String name) =>
      _guard(() => repository.rename(sound, name));

  Future<void> delete(Sound sound) => _guard(() async {
    if (playingId == sound.id) _audio.stop();
    await repository.delete(sound);
  });

  /// Plays the sound or ends it when it is running.
  Future<void> toggle(Sound sound) => _guard(() async {
    if (playingId == sound.id) return _audio.stop();
    final pcm = await repository.samples(sound);
    _audio.soundName = sound.name;
    await _audio.controller.play(sound.id, pcm);
  });

  void _recorded(Uint8List? pcm, MicFailure? failure) {
    if (_isDisposed) return;
    if (pcm != null) {
      unawaited(_guard(() => repository.add(_recordingName, pcm)));
      return;
    }
    problem = switch (failure) {
      null => SoundProblem.recordingTooShort,
      MicFailure.denied => SoundProblem.micDenied,
      MicFailure.busy => SoundProblem.micBusy,
    };
    notifyListeners();
  }

  /// Turns every expected failure into a [problem].
  Future<void> _guard(Future<void> Function() action) async {
    problem = null;
    try {
      await action();
    } on WavException catch (error) {
      problem = switch (error.problem) {
        WavProblem.notWav || WavProblem.unsupported => SoundProblem.unsupported,
        WavProblem.broken => SoundProblem.broken,
        WavProblem.empty => SoundProblem.empty,
        WavProblem.tooLong => SoundProblem.tooLong,
        WavProblem.tooBig => SoundProblem.tooBig,
      };
    } on StorageException catch (error) {
      problem = error.full ? SoundProblem.storageFull : SoundProblem.unreadable;
    }
    if (!_isDisposed) notifyListeners();
  }

  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    cancelImport();
    recorder.cancel();
    repository
      ..removeListener(notifyListeners)
      ..dispose();
    _audio.removeListener(notifyListeners);
    super.dispose();
  }
}
