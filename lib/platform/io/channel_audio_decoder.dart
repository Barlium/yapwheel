import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

import '../../core/audio/import_run.dart';
import '../../core/audio/wav.dart';
import '../../core/ports/audio_decoder.dart';
import 'file_sound_store.dart';

/// Uses the decoders of Android and iOS. They read from a file, so the picked
/// one is put into the folder for temporary files and deleted afterwards.
class ChannelAudioDecoder implements AudioDecoder {
  ChannelAudioDecoder(this._folder) {
    _channel.setMethodCallHandler((call) async {
      if (call.method != 'progress') return;
      final {'id': id, 'share': share} = call.arguments as Map;
      _runs[id]?.report((share as num).toDouble());
    });
  }

  static const _channel = MethodChannel('yapwheel/decoder');

  final Future<Directory> Function() _folder;
  final _runs = <int, ImportRun>{};
  int _lastId = 0;

  @override
  Future<Uint8List> decode(
    Uint8List file,
    ImportRun run, {
    required Duration limit,
  }) async {
    final id = ++_lastId;
    final copy = File('${(await _folder()).path}/import_$id');
    try {
      await guardStorage(() => copy.writeAsBytes(file));
      if (run.isCancelled) throw const ImportCancelled();
      _runs[id] = run;
      unawaited(run.whenCancelled.then((_) => _cancel(id)));
      final audio = await _channel.invokeMapMethod<String, Object>('decode', {
        'id': id,
        'path': copy.path,
        'maxMs': limit.inMilliseconds,
      });
      if (audio == null) throw const ImportCancelled();
      return writeWav(audio['pcm']! as Uint8List, rate: audio['rate']! as int);
    } on PlatformException catch (error) {
      throw WavException(
        WavProblem.values.asNameMap()[error.code] ?? WavProblem.broken,
      );
    } finally {
      _runs.remove(id);
      try {
        await copy.delete();
      } on FileSystemException {
        // Never written. The system clears this folder by itself.
      }
    }
  }

  Future<void> _cancel(int id) async {
    if (!_runs.containsKey(id)) return;
    await _channel.invokeMethod('cancel', {'id': id});
  }
}
