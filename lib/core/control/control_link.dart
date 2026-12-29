import 'dart:async';

import '../input/drive_command.dart';
import 'control_engine.dart';
import 'link_event.dart';

/// The way from the user interface to the [ControlEngine].
abstract interface class ControlLink {
  Stream<LinkEvent> get events;

  void connect(int attempt, String host, int port, Duration timeout);

  void heartbeat(DriveCommand command);

  void stop();

  void disconnect();

  Future<void> dispose();
}

/// Runs the engine directly, for tests with fake time.
class DirectControlLink implements ControlLink {
  DirectControlLink(
    ControlEngine Function(void Function(LinkEvent) emit) create,
  ) {
    _engine = create((event) {
      if (!_events.isClosed) _events.add(event);
    });
  }

  final _events = StreamController<LinkEvent>.broadcast(sync: true);
  late final ControlEngine _engine;

  @override
  Stream<LinkEvent> get events => _events.stream;

  @override
  void connect(int attempt, String host, int port, Duration timeout) =>
      unawaited(_engine.connect(attempt, host, port, timeout));

  @override
  void heartbeat(DriveCommand command) => _engine.heartbeat(command);

  @override
  void stop() => _engine.stop();

  @override
  void disconnect() => unawaited(_engine.disconnect());

  @override
  Future<void> dispose() async {
    await _engine.disconnect();
    await _events.close();
  }
}
