import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import '../ports/time.dart';
import 'robot_model.dart';

/// Puts real sockets around a [RobotModel]. Used by tests, practice mode and
/// `tool/fake_robot.dart`. Listens on `127.0.0.1` unless told otherwise.
class RobotSimulator {
  RobotSimulator(this.model, this._scheduler);

  final RobotModel model;
  final Scheduler _scheduler;

  /// Wait before the first status of a connection.
  Duration statusDelay = Duration.zero;

  /// Turns further control connections away, like a busy robot.
  bool singleClient = false;

  /// Sends status messages and pictures in small pieces.
  bool fragment = false;

  final _controls = <Socket>{};
  final _cameras = <HttpResponse>{};
  final _tasks = <ScheduledTask>[];
  ServerSocket? _control;
  HttpServer? _camera;
  RawDatagramSocket? _audio;

  int get controlPort => _control!.port;
  int get cameraPort => _camera!.port;
  int get audioPort => _audio!.port;

  Future<void> start({
    int controlPort = 0,
    int cameraPort = 0,
    int audioPort = 0,
    bool lan = false,
  }) async {
    final address = lan
        ? InternetAddress.anyIPv4
        : InternetAddress.loopbackIPv4;
    try {
      _control = await ServerSocket.bind(address, controlPort);
      _camera = await HttpServer.bind(address, cameraPort);
      _audio = await RawDatagramSocket.bind(address, audioPort);
    } on SocketException {
      await close();
      rethrow;
    }
    _control!.listen(_acceptControl);
    _camera!.listen(_acceptCamera);
    _audio!.listen((event) {
      if (event != RawSocketEvent.read) return;
      for (var data = _audio?.receive(); data != null;) {
        model.receiveAudio(data.data);
        data = _audio?.receive();
      }
    });
    _tasks
      ..add(_scheduler.every(RobotModel.statusInterval, _sendStatus))
      ..add(_scheduler.every(RobotModel.cameraInterval, _sendCamera));
  }

  /// Cuts all control connections.
  void dropControl() {
    for (final socket in _controls.toList()) {
      socket.destroy();
    }
    _controls.clear();
  }

  /// Cuts all camera streams.
  void dropCamera() {
    for (final response in _cameras.toList()) {
      _endCamera(response);
    }
  }

  Future<void> close() async {
    for (final task in _tasks) {
      task.cancel();
    }
    _tasks.clear();
    dropControl();
    dropCamera();
    _audio?.close();
    await _control?.close();
    await _camera?.close(force: true);
  }

  void _acceptControl(Socket socket) {
    if (singleClient && _controls.isNotEmpty) {
      socket.destroy();
      return;
    }
    model.connected();
    void join() {
      _controls.add(socket);
      _send(socket, model.nextStatus());
    }

    if (statusDelay == Duration.zero) {
      join();
    } else {
      _tasks.add(_scheduler.after(statusDelay, join));
    }
    void leave() {
      _controls.remove(socket);
      socket.destroy();
    }

    socket.listen(
      model.receiveControl,
      onError: (Object _) => leave(),
      onDone: leave,
    );
    // Without a listener a write to a vanished client ends the process.
    unawaited(socket.done.then((_) {}, onError: (Object _) => leave()));
  }

  void _sendStatus() {
    final status = model.nextStatus();
    for (final socket in _controls.toList()) {
      _send(socket, status);
    }
  }

  void _send(Socket socket, Uint8List? data) {
    if (data == null) return;
    if (!fragment) return socket.add(data);
    // Two halves with a pause arrive as separate reads.
    final middle = data.length ~/ 3;
    socket.add(Uint8List.sublistView(data, 0, middle));
    _scheduler.after(const Duration(milliseconds: 20), () {
      if (_controls.contains(socket)) {
        socket.add(Uint8List.sublistView(data, middle));
      }
    });
  }

  void _acceptCamera(HttpRequest request) {
    final response = request.response;
    if (request.method != 'GET' || request.uri.path != '/') {
      response.statusCode = HttpStatus.notFound;
      unawaited(response.close());
      return;
    }
    response
      ..bufferOutput = false
      ..headers.set(
        HttpHeaders.contentTypeHeader,
        'multipart/x-mixed-replace; boundary=${RobotModel.boundary}',
      );
    _cameras.add(response);
    void gone(Object? _) => _cameras.remove(response);
    unawaited(response.done.then(gone, onError: gone));
  }

  void _sendCamera() {
    if (_cameras.isEmpty) return;
    final part = model.nextCameraPart();
    if (part == null) return;
    for (final response in _cameras.toList()) {
      if (!fragment) {
        response.add(part);
        continue;
      }
      for (var start = 0; start < part.length; start += 700) {
        final end = start + 700 < part.length ? start + 700 : part.length;
        response.add(Uint8List.sublistView(part, start, end));
      }
    }
  }

  void _endCamera(HttpResponse response) {
    _cameras.remove(response);
    unawaited(response.close().then((_) {}, onError: (Object _) {}));
  }
}
