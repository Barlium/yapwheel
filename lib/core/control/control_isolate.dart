import 'dart:async';
import 'dart:isolate';

import '../input/drive_command.dart';
import '../ports/control_transport.dart';
import '../ports/time.dart';
import 'control_engine.dart';
import 'control_link.dart';
import 'link_event.dart';

/// Creates the outside world inside another isolate. All members have to be
/// constructors or static functions.
class IsolateEnvironment {
  const IsolateEnvironment({
    required this.createTransport,
    required this.createClock,
    required this.createScheduler,
  });

  final ControlTransportFactory createTransport;
  final MonotonicClock Function() createClock;
  final Scheduler Function() createScheduler;
}

/// Runs the [ControlEngine] in an isolate of its own. If the user interface
/// hangs, the engine still notices and stops the robot (SAFE-3).
class ControlIsolate implements ControlLink {
  ControlIsolate(this._environment);

  final IsolateEnvironment _environment;
  final _events = StreamController<LinkEvent>.broadcast(sync: true);
  final _waiting = <_Request>[];
  final _ended = Completer<void>();
  ReceivePort? _inbox;
  SendPort? _engine;
  int _attempt = 0;

  @override
  Stream<LinkEvent> get events => _events.stream;

  @override
  void connect(int attempt, String host, int port, Duration timeout) {
    _attempt = attempt;
    _send(_Connect(attempt, host, port, timeout));
  }

  @override
  void heartbeat(DriveCommand command) => _send(_Heartbeat(command));

  @override
  void stop() => _send(const _Stop());

  @override
  void disconnect() => _send(const _Disconnect());

  @override
  Future<void> dispose() async {
    if (_inbox != null) {
      _send(const _Dispose());
      await _ended.future;
    }
    if (!_events.isClosed) await _events.close();
  }

  void _send(_Request request) {
    if (_inbox == null) unawaited(_start());
    final engine = _engine;
    engine == null ? _waiting.add(request) : engine.send(request);
  }

  Future<void> _start() async {
    final inbox = _inbox = ReceivePort();
    inbox.listen(_receive);
    await Isolate.spawn(
      _run,
      (inbox.sendPort, _environment),
      onExit: inbox.sendPort,
      debugName: 'control',
    );
  }

  void _receive(Object? message) {
    switch (message) {
      case final SendPort port:
        _engine = port;
        _waiting
          ..forEach(port.send)
          ..clear();
      case final LinkEvent event:
        if (!_events.isClosed) _events.add(event);
      case null:
        // The isolate ended, on request or because of a bug in it.
        _inbox?.close();
        _inbox = _engine = null;
        if (!_ended.isCompleted) _ended.complete();
        if (!_events.isClosed) {
          const error = LinkException(LinkFailureKind.other, 'Isolate ended');
          _events.add(LinkClosed(_attempt, error));
        }
    }
  }

  static void _run((SendPort, IsolateEnvironment) boot) {
    final (outbox, environment) = boot;
    final inbox = ReceivePort();
    final engine = ControlEngine(
      createTransport: environment.createTransport,
      clock: environment.createClock(),
      scheduler: environment.createScheduler(),
      emit: outbox.send,
    );
    outbox.send(inbox.sendPort);
    inbox.listen((message) async {
      switch (message as _Request) {
        case _Connect(:final attempt, :final host, :final port, :final timeout):
          await engine.connect(attempt, host, port, timeout);
        case _Heartbeat(:final command):
          engine.heartbeat(command);
        case _Stop():
          engine.stop();
        case _Disconnect():
          await engine.disconnect();
        case _Dispose():
          await engine.disconnect();
          Isolate.exit();
      }
    });
  }
}

sealed class _Request {
  const _Request();
}

class _Connect extends _Request {
  const _Connect(this.attempt, this.host, this.port, this.timeout);

  final int attempt;
  final String host;
  final int port;
  final Duration timeout;
}

class _Heartbeat extends _Request {
  const _Heartbeat(this.command);

  final DriveCommand command;
}

class _Stop extends _Request {
  const _Stop();
}

class _Disconnect extends _Request {
  const _Disconnect();
}

class _Dispose extends _Request {
  const _Dispose();
}
