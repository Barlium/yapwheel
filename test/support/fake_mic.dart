import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:yapwheel/core/audio/pcm.dart';
import 'package:yapwheel/core/ports/mic_source.dart';
import 'package:yapwheel/core/ports/time.dart';

/// Delivers a tone in blocks of 20 ms, in the rhythm of the given time.
class FakeMic implements MicSource {
  FakeMic(this._scheduler);

  static const _block = Duration(milliseconds: 20);

  final Scheduler _scheduler;

  /// Outcome of coming starts, null means success.
  MicFailure? failure;
  int rate = 44100;
  double frequency = 440;
  double amplitude = 20000;

  /// Delivers this much at once after opening, like some phones do.
  Duration burst = Duration.zero;

  /// How long opening and closing take.
  Duration delay = Duration.zero;

  /// Every start and stop in order.
  final log = <String>[];
  MicStream? stream;
  StreamController<Uint8List>? _chunks;
  ScheduledTask? _ticker;

  bool get isOpen => _chunks != null;

  @override
  Future<MicStream> start() async {
    log.add('start');
    if (isOpen) throw StateError('microphone opened twice');
    await _wait();
    if (failure case final failure?) throw MicException(failure, 'fake');
    // ignore: close_sinks, stop() and interrupt() close it
    final chunks = _chunks = StreamController<Uint8List>(sync: true);
    var position = 0;
    void deliver() {
      final count = rate ~/ 50;
      final samples = [
        for (var i = 0; i < count; i++)
          amplitude * sin(2 * pi * frequency * (position + i) / rate),
      ];
      position += count;
      chunks.add(encodePcm16(samples));
    }

    _ticker = _scheduler.every(_block, deliver);
    _scheduler.after(_block, () {
      for (var i = 0; i < burst.inMilliseconds ~/ 20; i++) {
        if (isOpen) deliver();
      }
    });
    return stream = MicStream(sampleRate: rate, chunks: chunks.stream);
  }

  /// The system takes the microphone away.
  void interrupt() {
    _ticker?.cancel();
    unawaited(_chunks?.close());
  }

  void breakDown() => _chunks!.addError(StateError('fake'));

  @override
  Future<void> stop() async {
    log.add('stop');
    _ticker?.cancel();
    final chunks = _chunks;
    await _wait();
    _chunks = null;
    unawaited(chunks?.close());
  }

  Future<void> _wait() async {
    if (delay == Duration.zero) return;
    final done = Completer<void>();
    _scheduler.after(delay, done.complete);
    await done.future;
  }
}
