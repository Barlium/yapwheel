import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import '../ports/camera_source.dart';
import '../ports/time.dart';
import 'camera_engine.dart';

/// The way from the user interface to the [CameraEngine].
abstract interface class CameraLink {
  /// Restored JPEGs. Problems arrive as stream errors, frames may follow.
  Stream<Uint8List> get frames;

  void open(String host, int port);

  void close();

  Future<void> dispose();
}

/// Runs the engine directly, for tests with fake time.
class DirectCameraLink implements CameraLink {
  DirectCameraLink(CameraSourceFactory createSource, Scheduler scheduler) {
    _engine = CameraEngine(
      createSource: createSource,
      scheduler: scheduler,
      onFrame: _frames.add,
      onError: _frames.addError,
    );
  }

  final _frames = StreamController<Uint8List>.broadcast(sync: true);
  late final CameraEngine _engine;

  @override
  Stream<Uint8List> get frames => _frames.stream;

  @override
  void open(String host, int port) => _engine.open(host, port);

  @override
  void close() => _engine.close();

  @override
  Future<void> dispose() async {
    _engine.close();
    await _frames.close();
  }
}

/// What the camera isolate needs. All functions have to be static.
typedef CameraBoot = ({
  SendPort outbox,
  CameraSourceFactory createSource,
  Scheduler Function() createScheduler,
  String host,
  int port,
});

/// Runs the engine in an isolate of its own, one for each opened camera.
class CameraIsolate implements CameraLink {
  CameraIsolate({required this.createSource, required this.createScheduler});

  final CameraSourceFactory createSource;
  final Scheduler Function() createScheduler;
  final _frames = StreamController<Uint8List>.broadcast(sync: true);
  void Function()? _end;

  @override
  Stream<Uint8List> get frames => _frames.stream;

  @override
  void open(String host, int port) {
    close();
    final inbox = ReceivePort();
    SendPort? stop;
    var ended = false;
    _end = () {
      ended = true;
      stop?.send(null);
    };
    inbox.listen((message) {
      switch (message) {
        case final SendPort sendPort:
          stop = sendPort;
          if (ended) sendPort.send(null);
        case final TransferableTypedData data:
          if (!ended) _frames.add(data.materialize().asUint8List());
        case final String error:
          if (!ended) _frames.addError(error);
        case null:
          inbox.close();
      }
    });
    unawaited(
      Isolate.spawn(
        _run,
        (
          outbox: inbox.sendPort,
          createSource: createSource,
          createScheduler: createScheduler,
          host: host,
          port: port,
        ),
        onExit: inbox.sendPort,
        debugName: 'camera',
      ),
    );
  }

  @override
  void close() {
    _end?.call();
    _end = null;
  }

  @override
  Future<void> dispose() async {
    close();
    await _frames.close();
  }

  static void _run(CameraBoot boot) {
    final engine = CameraEngine(
      createSource: boot.createSource,
      scheduler: boot.createScheduler(),
      onFrame: (jpeg) =>
          boot.outbox.send(TransferableTypedData.fromList([jpeg])),
      onError: boot.outbox.send,
    )..open(boot.host, boot.port);
    final inbox = ReceivePort();
    boot.outbox.send(inbox.sendPort);
    inbox.listen((_) {
      engine.close();
      Isolate.exit();
    });
  }
}
