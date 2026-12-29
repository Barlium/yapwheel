import 'dart:async';
import 'dart:typed_data';

import '../input/drive_command.dart';
import '../ports/control_transport.dart';
import '../ports/network_binder.dart';
import '../ports/time.dart';
import '../protocol/protocol_constants.dart';
import '../protocol/status_parser.dart';
import '../telemetry/battery_estimate.dart';
import 'control_link.dart';
import 'link_event.dart';
import 'link_state.dart';

/// Leads through a connection: Wi-Fi, TCP, first status, driving, breaks.
class ControlSession {
  ControlSession({
    required this.link,
    required this.binder,
    required this.clock,
    required this.scheduler,
    required this.command,
    required this.onState,
    required this.onTelemetry,
    this.retryWindow = Duration.zero,
  }) {
    _events = link.events.listen(_handle);
    _lost = binder.lost.listen((_) => _wifiLost());
  }

  final ControlLink link;
  final NetworkBinder binder;
  final MonotonicClock clock;
  final Scheduler scheduler;

  /// What the user wants right now, asked for with every heartbeat.
  final DriveCommand Function() command;
  final void Function(LinkState state) onState;
  final void Function() onTelemetry;

  /// How long failed first attempts are repeated. iOS needs this because its
  /// permission prompt makes them fail.
  final Duration retryWindow;

  late final StreamSubscription<LinkEvent> _events;
  late final StreamSubscription<void> _lost;
  ScheduledTask? _heartbeat;
  ScheduledTask? _delayed;
  LinkState _state = LinkState.disconnected;
  RobotEndpoint? _endpoint;
  int _attempt = 0;
  Duration _startedAt = Duration.zero;
  bool _reconnectUsed = false;
  var _batteryEstimate = BatteryEstimate();

  LinkState get state => _state;
  RobotEndpoint? get endpoint => _endpoint;

  RobotStatus? lastStatus;
  Duration? lastStatusAt;
  Uint8List? lastSent;

  /// Raw reason of the last failure, only for Diagnostics.
  String lastError = '';

  int? get battery => _batteryEstimate.display;

  int? get wifi {
    final status = lastStatus;
    return status != null && status.hasValidWifi ? status.wifi : null;
  }

  Duration? get statusAge {
    final at = lastStatusAt;
    return at == null ? null : clock.elapsed - at;
  }

  /// SAFE-9: sound may only run while this is true.
  bool get isStatusFresh {
    final age = statusAge;
    return _state.phase == LinkPhase.ready &&
        age != null &&
        age < ControlTiming.statusTimeout;
  }

  /// Does nothing while a connection is active, so tapping twice is harmless.
  /// Replaces a silent attempt.
  Future<void> connect(RobotEndpoint endpoint, {bool silent = false}) async {
    if (_state.isActive && !(_state.isSilent && !silent)) return;
    if (_state.isActive) link.disconnect();
    _endpoint = endpoint;
    _startedAt = clock.elapsed;
    _reconnectUsed = false;
    lastError = '';
    _batteryEstimate = BatteryEstimate();
    lastStatus = null;
    lastStatusAt = null;
    final attempt = ++_attempt;
    _set(LinkState(LinkPhase.connecting, isSilent: silent));
    if (!endpoint.isPractice) {
      final result = await binder.bind(
        silent
            ? ControlTiming.autoConnectTimeout
            : ControlTiming.networkBindTimeout,
      );
      if (attempt != _attempt) return;
      if (result != BindResult.bound) {
        lastError = 'Wi-Fi binding: ${result.name}';
        return _fail(LinkFailureKind.unreachable);
      }
    }
    _open();
  }

  /// Ends the connection for good, or gives up waiting.
  Future<void> disconnect() async {
    _attempt++;
    _stopTasks();
    link.disconnect();
    _set(LinkState.disconnected);
    await binder.release();
  }

  void stop() => link.stop();

  /// Sends the current command without waiting for the next heartbeat.
  void push() {
    if (_heartbeat != null) link.heartbeat(command());
  }

  Future<void> dispose() async {
    _attempt++;
    _stopTasks();
    unawaited(_events.cancel());
    unawaited(_lost.cancel());
    await link.dispose();
    await binder.release();
  }

  void _open() => link.connect(
    _attempt,
    _endpoint!.host,
    _endpoint!.controlPort,
    _state.isSilent
        ? ControlTiming.autoConnectTimeout
        : ControlTiming.connectTimeout,
  );

  void _handle(LinkEvent event) {
    if (event.attempt != _attempt) return;
    switch (event) {
      case LinkOpened():
        _waitForStatus();
      case LinkStatus(:final bytes):
        lastStatus = RobotStatus(bytes);
        lastStatusAt = clock.elapsed;
        _batteryEstimate.update(lastStatus!.battery);
        onTelemetry();
      case LinkUnlocked():
        _delayed?.cancel();
        _reconnectUsed = false;
        _set(const LinkState(LinkPhase.ready, wasConnected: true));
      case LinkLocked():
        _set(const LinkState(LinkPhase.locked, wasConnected: true));
      case LinkSent(:final bytes):
        lastSent = bytes;
      case LinkClosed(:final error):
        if (error != null) _closed(error);
    }
  }

  void _waitForStatus() {
    final before = _state.wasConnected;
    _set(LinkState(LinkPhase.waitingForStatus, wasConnected: before));
    _heartbeat?.cancel();
    _heartbeat = scheduler.every(ControlTiming.heartbeatInterval, push);
    push();
    _delayed = scheduler.after(ControlTiming.slowStatusHint, () {
      _set(
        LinkState(
          LinkPhase.waitingForStatus,
          wasConnected: before,
          isSlow: true,
        ),
      );
    });
  }

  void _closed(LinkException error) {
    lastError = error.detail;
    final phase = _state.phase;
    final before = _state.wasConnected;
    _stopTasks();
    if (phase != LinkPhase.connecting) {
      // The connection had worked. Try again exactly once.
      if (_reconnectUsed) return _fail(error.kind);
      _reconnectUsed = true;
      return _retry(ControlTiming.reconnectDelay, before);
    }
    final waited = clock.elapsed - _startedAt;
    final mayRepeat = !_reconnectUsed && !_state.isSilent;
    if (mayRepeat && waited < retryWindow) {
      return _retry(ControlTiming.localNetworkRetryDelay, before);
    }
    _fail(error.kind);
  }

  void _retry(Duration delay, bool wasConnected) {
    _attempt++;
    _set(LinkState(LinkPhase.connecting, wasConnected: wasConnected));
    _delayed = scheduler.after(delay, _open);
  }

  void _wifiLost() {
    if (!_state.isActive || (_endpoint?.isPractice ?? true)) return;
    lastError = 'Wi-Fi lost';
    link.disconnect();
    _fail(LinkFailureKind.unreachable);
  }

  void _fail(LinkFailureKind kind) {
    _attempt++;
    _stopTasks();
    _set(
      _state.isSilent
          ? LinkState.disconnected
          : LinkState(
              LinkPhase.failed,
              failure: kind,
              wasConnected: _state.wasConnected,
            ),
    );
    unawaited(binder.release());
  }

  void _stopTasks() {
    _heartbeat?.cancel();
    _heartbeat = null;
    _delayed?.cancel();
    _delayed = null;
  }

  void _set(LinkState state) {
    _state = state;
    onState(state);
  }
}
