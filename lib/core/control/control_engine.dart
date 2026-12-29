import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import '../input/drive_command.dart';
import '../ports/control_transport.dart';
import '../ports/time.dart';
import '../protocol/control_packet.dart';
import '../protocol/protocol_constants.dart';
import '../protocol/status_parser.dart';
import 'link_event.dart';

/// Decides what the robot is told and when. The safety rules live here,
/// without isolate and without socket, so tests can control the time.
class ControlEngine {
  ControlEngine({
    required this.createTransport,
    required this.clock,
    required this.scheduler,
    required this.emit,
  });

  final ControlTransportFactory createTransport;
  final MonotonicClock clock;
  final Scheduler scheduler;
  final void Function(LinkEvent event) emit;

  ControlTransport? _transport;
  StreamSubscription<Uint8List>? _incoming;
  ScheduledTask? _sendTask;
  ScheduledTask? _watchTask;
  var _parser = StatusParser();
  int _attempt = 0;
  bool _open = false;
  bool _locked = true;
  int _throttle = 0;
  int _steering = 0;
  int _lastGesture = 0;

  /// Gestures up to this one may not move the robot any more (SAFE-4).
  int _blockedGesture = 0;
  Duration? _lastStatus;
  Duration _lastHeartbeat = Duration.zero;
  Duration _lastSend = Duration.zero;

  /// Starts a connection unless there is one already.
  Future<void> connect(
    int attempt,
    String host,
    int port,
    Duration timeout,
  ) async {
    if (_transport != null) return;
    final transport = _transport = createTransport();
    _attempt = attempt;
    try {
      await transport.open(host, port, timeout);
    } on LinkException catch (error) {
      if (_transport == transport) await _end(error);
      return;
    }
    if (_transport != transport) return _sayGoodbye(transport);
    _begin(transport);
  }

  /// SAFE-1: a new connection starts locked, whatever happened before.
  void _begin(ControlTransport transport) {
    _open = true;
    _locked = true;
    _throttle = _steering = 0;
    _lastStatus = null;
    _lastHeartbeat = clock.elapsed;
    _parser = StatusParser();
    _incoming = transport.incoming.listen(
      _receive,
      onError: (Object error) => _end(
        error is LinkException
            ? error
            : LinkException(LinkFailureKind.closed, '$error'),
      ),
      onDone: () =>
          _end(const LinkException(LinkFailureKind.closed, 'Robot hung up')),
    );
    emit(LinkOpened(_attempt));
    _sendNow();
  }

  /// The user interface is alive and wants [command].
  void heartbeat(DriveCommand command) {
    if (!_open) return;
    _checkTimeouts();
    _lastHeartbeat = clock.elapsed;
    _lastGesture = max(_lastGesture, command.gesture);
    if (_locked) {
      _blockedGesture = max(_blockedGesture, command.gesture);
      _tryUnlock();
    }
    final allowed = !_locked && command.gesture > _blockedGesture;
    _setAxes(allowed ? command.throttle : 0, allowed ? command.steering : 0);
  }

  /// SAFE-7: stands still until the user starts a new gesture.
  void stop() {
    if (!_open) return;
    _blockedGesture = max(_blockedGesture, _lastGesture);
    _throttle = _steering = 0;
    _sendNow();
  }

  Future<void> disconnect() async {
    if (_transport != null) await _end(null);
  }

  void _receive(Uint8List data) {
    for (final status in _parser.feed(data)) {
      _checkTimeouts();
      _lastStatus = clock.elapsed;
      emit(LinkStatus(_attempt, status.bytes));
      _tryUnlock();
    }
  }

  void _tryUnlock() {
    if (!_locked || _timeoutReason() != null) return;
    _locked = false;
    _blockedGesture = max(_blockedGesture, _lastGesture);
    emit(LinkUnlocked(_attempt));
    _watch();
  }

  /// SAFE-2 and SAFE-3.
  void _checkTimeouts() {
    final reason = _timeoutReason();
    if (_locked || reason == null) return;
    _locked = true;
    _blockedGesture = max(_blockedGesture, _lastGesture);
    _setAxes(0, 0);
    // Sending the neutral packet may have ended the connection.
    if (_open) emit(LinkLocked(_attempt, reason));
  }

  LockReason? _timeoutReason() {
    final now = clock.elapsed;
    final status = _lastStatus;
    if (status == null || now - status >= ControlTiming.statusTimeout) {
      return LockReason.statusMissing;
    }
    if (now - _lastHeartbeat >= ControlTiming.heartbeatTimeout) {
      return LockReason.heartbeatMissing;
    }
    return null;
  }

  /// Wakes up when the next time limit could be reached.
  void _watch() {
    _watchTask?.cancel();
    if (_locked || !_open) return;
    final statusEnd = _lastStatus! + ControlTiming.statusTimeout;
    final heartbeatEnd = _lastHeartbeat + ControlTiming.heartbeatTimeout;
    final end = statusEnd < heartbeatEnd ? statusEnd : heartbeatEnd;
    _watchTask = scheduler.after(_wait(end - clock.elapsed), () {
      _checkTimeouts();
      _watch();
    });
  }

  void _setAxes(int throttle, int steering) {
    if (throttle == _throttle && steering == _steering) return;
    _throttle = throttle;
    _steering = steering;
    final wait = _lastSend + ControlTiming.minimumGap - clock.elapsed;
    final isNeutral = throttle == 0 && steering == 0;
    if (isNeutral || wait <= Duration.zero) {
      _sendNow();
    } else {
      _sendAfter(wait);
    }
  }

  void _sendAfter(Duration wait) {
    _sendTask?.cancel();
    _sendTask = scheduler.after(_wait(wait), _sendNow);
  }

  void _sendNow() {
    final transport = _transport;
    if (!_open || transport == null) return;
    final packet = buildControlPacket(throttle: _throttle, steering: _steering);
    try {
      transport.send(packet);
    } on LinkException catch (error) {
      unawaited(_end(error));
      return;
    }
    _lastSend = clock.elapsed;
    emit(LinkSent(_attempt, packet));
    _sendAfter(ControlTiming.keepAlive);
  }

  Future<void> _end(LinkException? error) async {
    final transport = _transport;
    if (transport == null) return;
    final wasOpen = _open;
    _transport = null;
    _open = false;
    _locked = true;
    _throttle = _steering = 0;
    _sendTask?.cancel();
    _watchTask?.cancel();
    unawaited(_incoming?.cancel());
    _incoming = null;
    if (wasOpen) {
      await _sayGoodbye(transport);
    } else if (error != null) {
      await transport.close();
    }
    // An attempt that is still opening closes itself in connect().
    emit(LinkClosed(_attempt, error));
  }

  /// SAFE-8: the last packet before closing is neutral.
  Future<void> _sayGoodbye(ControlTransport transport) async {
    try {
      transport.send(buildControlPacket());
    } on LinkException {
      // Already gone. There is nobody left to stop.
    }
    await transport.close();
  }

  /// Timers count whole milliseconds. Rounding up avoids waking too early.
  static Duration _wait(Duration duration) =>
      Duration(milliseconds: max(0, (duration.inMicroseconds / 1000).ceil()));
}
