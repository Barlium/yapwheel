import 'dart:typed_data';

import '../ports/mic_source.dart';
import '../protocol/protocol_constants.dart';
import 'mic_line.dart';
import 'pcm.dart';

/// Records a sound for later. Needs no robot.
class SoundRecorder {
  SoundRecorder({
    required this.microphone,
    required this.onChange,
    required this.onEnd,
  });

  static final _maxBytes =
      AudioFormat.sampleRate * 2 * SoundLimits.maxRecording.inSeconds;

  final MicLine microphone;
  final void Function() onChange;

  /// The samples, or null when it was cancelled, too short or failed.
  final void Function(Uint8List? pcm, MicFailure? failure) onEnd;

  final _recorded = BytesBuilder(copy: false);
  MicRun? _run;
  bool _discard = false;

  bool get isRecording => _run != null;

  Duration get length =>
      Duration(milliseconds: _recorded.length * 500 ~/ AudioFormat.sampleRate);

  void start() {
    if (isRecording) return;
    _recorded.clear();
    _discard = false;
    _run = microphone.start(onSamples: _add, onEnd: _finish);
    onChange();
  }

  /// Keeps what was recorded so far.
  void stop() => _run?.end();

  void cancel() {
    _discard = true;
    stop();
  }

  void _add(List<double> samples) {
    _recorded.add(encodePcm16(samples));
    onChange();
    if (length >= SoundLimits.maxRecording) stop();
  }

  /// A lost microphone still leaves the part before it.
  void _finish(MicFailure? failure, {required bool started}) {
    _run = null;
    final isUsable = !_discard && length >= SoundLimits.minRecording;
    final all = _recorded.takeBytes();
    final end = all.length < _maxBytes ? all.length : _maxBytes;
    onChange();
    onEnd(
      isUsable ? Uint8List.sublistView(all, 0, end) : null,
      isUsable || _discard ? null : failure,
    );
  }
}
