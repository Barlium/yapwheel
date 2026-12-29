import 'dart:async';

import '../ports/mic_source.dart';
import 'pcm.dart';
import 'resampler.dart';

/// One use of the microphone. Ends exactly once.
class MicRun {
  MicRun._({required this.onSamples, required this.onEnd});

  /// Samples at the robot's rate.
  final void Function(List<double> samples) onSamples;

  /// Null when it was ended on purpose.
  final void Function(MicFailure? failure, {required bool started}) onEnd;
  final _ended = Completer<void>();
  bool _started = false;

  bool get isEnded => _ended.isCompleted;

  void end([MicFailure? failure]) {
    if (isEnded) return;
    _ended.complete();
    onEnd(failure, started: _started);
  }
}

/// Lets talking and recording use the one microphone after each other.
///
/// Opening and closing it takes time. A quick release and new press (F-14)
/// therefore waits in line until the previous use is really closed.
class MicLine {
  MicLine(this._source);

  final MicSource _source;
  Future<void> _last = Future.value();
  String lastError = '';

  MicRun start({
    required void Function(List<double> samples) onSamples,
    required void Function(MicFailure? failure, {required bool started}) onEnd,
  }) {
    final run = MicRun._(onSamples: onSamples, onEnd: onEnd);
    _last = _last.then((_) => _use(run));
    return run;
  }

  Future<void> _use(MicRun run) async {
    if (run.isEnded) return;
    StreamSubscription<void>? listening;
    try {
      final stream = await _source.start();
      if (!run.isEnded) {
        run._started = true;
        listening = _listen(stream, run);
        await run._ended.future;
      }
    } on MicException catch (error) {
      lastError = '$error';
      run.end(error.failure);
    }
    unawaited(listening?.cancel());
    await _source.stop();
  }

  StreamSubscription<void> _listen(MicStream stream, MicRun run) {
    var resampler = Resampler(stream.sampleRate);
    return stream.chunks.listen(
      (chunk) {
        if (run.isEnded) return;
        if (resampler.inputRate != stream.sampleRate) {
          resampler = Resampler(stream.sampleRate);
        }
        run.onSamples(resampler.process(decodePcm16(chunk)));
      },
      onError: (Object error) {
        lastError = '$error';
        run.end(MicFailure.busy);
      },
      onDone: () => run.end(MicFailure.busy),
    );
  }
}
