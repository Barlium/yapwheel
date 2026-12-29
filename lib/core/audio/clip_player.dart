import 'dart:typed_data';

import '../ports/time.dart';
import '../protocol/protocol_constants.dart';
import 'pcm.dart';

/// Sends a sound in the rhythm of its samples. The time always comes from the
/// monotonic clock and is never summed up from timers, so nothing drifts.
class ClipPlayer {
  ClipPlayer({
    required this.clock,
    required this.scheduler,
    required this.send,
    required this.onEnd,
  });

  /// One packet waits at the robot while the next one is on its way.
  static const _lead = 1;

  /// After a hang the sound continues later instead of sending a burst.
  static const _maxBurst = 2;
  static const _interval = Duration(milliseconds: 10);

  final MonotonicClock clock;
  final Scheduler scheduler;
  final void Function(Uint8List packet) send;
  final void Function() onEnd;

  List<Uint8List> _packets = const [];
  ScheduledTask? _ticker;
  int _sent = 0;
  double _startMicros = 0;

  bool get isPlaying => _ticker != null;

  Duration get remaining => isPlaying
      ? Duration(
          microseconds: (_packets.length * AudioFormat.packetMicros - _played)
              .clamp(0, double.infinity)
              .round(),
        )
      : Duration.zero;

  double get _played => clock.elapsed.inMicroseconds - _startMicros;

  void play(Uint8List pcm) {
    stop();
    _packets = packetsOf(pcm);
    _sent = 0;
    _startMicros = clock.elapsed.inMicroseconds.toDouble();
    _ticker = scheduler.every(_interval, _tick);
    _tick();
  }

  void stop() {
    _ticker?.cancel();
    _ticker = null;
  }

  void _tick() {
    var due = _played ~/ AudioFormat.packetMicros + 1 + _lead;
    if (due - _sent > _maxBurst) {
      final late = due - _sent - _maxBurst;
      _startMicros += late * AudioFormat.packetMicros;
      due -= late;
    }
    while (isPlaying && _sent < due && _sent < _packets.length) {
      send(_packets[_sent++]);
    }
    if (isPlaying && _played >= _packets.length * AudioFormat.packetMicros) {
      stop();
      onEnd();
    }
  }
}
