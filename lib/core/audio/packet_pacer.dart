import 'dart:collection';
import 'dart:typed_data';

import '../ports/time.dart';
import '../protocol/protocol_constants.dart';

/// Keeps the voice in the rhythm of the robot.
///
/// Phones deliver the microphone in bursts, some send almost a second at once
/// right after opening it. The robot expects one packet every 58 ms.
class PacketPacer {
  PacketPacer({
    required this._clock,
    required this._scheduler,
    required this.send,
  });

  /// More than this would only be heard later and later, so the oldest go.
  static const maxWaiting = 4;

  final MonotonicClock _clock;
  final Scheduler _scheduler;
  final void Function(Uint8List packet) send;

  final _waiting = Queue<Uint8List>();
  double _nextDue = 0;
  ScheduledTask? _timer;

  void add(Uint8List packet) {
    _waiting.add(packet);
    if (_waiting.length > maxWaiting) _waiting.removeFirst();
    if (_timer == null) _sendDue();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _waiting.clear();
  }

  void _sendDue() {
    _timer = null;
    while (_waiting.isNotEmpty) {
      final now = _clock.elapsed.inMicroseconds;
      if (now < _nextDue) {
        _timer = _scheduler.after(
          Duration(microseconds: (_nextDue - now).ceil()),
          _sendDue,
        );
        return;
      }
      // After a delay it may catch up by one packet, not more.
      final earliest = now - AudioFormat.packetMicros;
      if (_nextDue < earliest) _nextDue = earliest;
      _nextDue += AudioFormat.packetMicros;
      send(_waiting.removeFirst());
    }
  }
}
