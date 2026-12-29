import 'dart:async';
import 'dart:typed_data';

import 'package:yapwheel/core/ports/camera_source.dart';
import 'package:yapwheel/core/ports/control_transport.dart';
import 'package:yapwheel/core/ports/datagram_sink.dart';
import 'package:yapwheel/core/ports/time.dart';
import 'package:yapwheel/core/protocol/control_packet.dart';
import 'package:yapwheel/core/protocol/frame_parser.dart';
import 'package:yapwheel/core/sim/robot_model.dart';

/// One packet that left the app.
class SentPacket {
  SentPacket(this.ms, this.bytes);

  final int ms;
  final Uint8List bytes;

  int get steering => decodeAxis(bytes[7]);
  int get throttle => decodeAxis(bytes[9]);
  (int, int) get axes => (throttle, steering);

  @override
  String toString() => '$axes@$ms';
}

/// The robot's side of the network, in memory. With a [model] it answers like
/// the robot, without one the test delivers every byte.
class FakeNetwork {
  FakeNetwork(this.clock, this.scheduler, {this.model});

  final MonotonicClock clock;
  final Scheduler scheduler;
  final RobotModel? model;

  final transports = <FakeControlTransport>[];
  final cameras = <FakeCameraSource>[];
  final datagrams = <FakeDatagramSink>[];

  /// Outcome of coming connection attempts, null means success.
  LinkFailureKind? connectFailure;
  Duration connectDelay = Duration.zero;
  bool failWrites = false;

  /// Outcome of coming camera connections, null means success.
  int? cameraStatus;
  bool failDatagramOpen = false;
  bool failDatagrams = false;

  FakeControlTransport get transport => transports.last;
  FakeCameraSource get camera => cameras.last;

  /// All packets of all connections.
  List<SentPacket> get sent => [
    for (final transport in transports) ...transport.sent,
  ];

  ControlTransport createTransport() {
    final transport = FakeControlTransport(this);
    transports.add(transport);
    return transport;
  }

  CameraSource createCamera() {
    final camera = FakeCameraSource(this);
    cameras.add(camera);
    return camera;
  }

  DatagramSink createDatagrams() {
    final sink = FakeDatagramSink(this);
    datagrams.add(sink);
    return sink;
  }
}

class FakeControlTransport implements ControlTransport {
  FakeControlTransport(this._network);

  final FakeNetwork _network;
  final sent = <SentPacket>[];
  final _incoming = StreamController<Uint8List>();
  ScheduledTask? _status;
  bool isOpen = false;
  bool closed = false;
  (String, int)? target;
  Duration? timeout;

  @override
  Future<void> open(String host, int port, Duration timeout) async {
    target = (host, port);
    this.timeout = timeout;
    final failure = _network.connectFailure;
    if (_network.connectDelay > Duration.zero) {
      final opened = Completer<void>();
      final delay = _network.connectDelay;
      final isTooSlow = delay > timeout;
      _network.scheduler.after(isTooSlow ? timeout : delay, opened.complete);
      await opened.future;
      if (isTooSlow) throw const LinkException(LinkFailureKind.timeout, 'fake');
    }
    if (failure != null) throw LinkException(failure, 'fake');
    isOpen = true;
    final model = _network.model;
    if (model == null) return;
    model.connected();
    void sendStatus() {
      final status = model.nextStatus();
      if (status != null) deliver(status);
    }

    scheduleMicrotask(sendStatus);
    _status = _network.scheduler.every(RobotModel.statusInterval, sendStatus);
  }

  @override
  Stream<Uint8List> get incoming => _incoming.stream;

  void deliver(List<int> bytes) {
    if (!_incoming.isClosed) _incoming.add(Uint8List.fromList(bytes));
  }

  /// A status like the robot sends it.
  void deliverStatus({int battery = 60, int wifi = 5}) =>
      deliver([0xee, 1, battery, wifi, ...List.filled(17, 0), 0xdd]);

  /// The robot closes the connection.
  void drop() {
    _status?.cancel();
    if (!_incoming.isClosed) unawaited(_incoming.close());
  }

  @override
  void send(Uint8List packet) {
    if (_network.failWrites || closed) {
      throw const LinkException(LinkFailureKind.closed, 'fake write');
    }
    sent.add(SentPacket(_network.clock.elapsed.inMilliseconds, packet));
    _network.model?.receiveControl(packet);
  }

  @override
  Future<void> close() async {
    closed = true;
    drop();
  }
}

class FakeCameraSource implements CameraSource {
  FakeCameraSource(this._network);

  final FakeNetwork _network;
  StreamController<Uint8List>? _output;
  ScheduledTask? _frames;

  bool get isListening => _output?.hasListener ?? false;

  @override
  Stream<Uint8List> open(String host, int port) {
    final output = StreamController<Uint8List>(
      onCancel: () => _frames?.cancel(),
    );
    _output = output;
    final status = _network.cameraStatus;
    if (status != null) {
      output.addError(CameraStreamException('HTTP $status'));
      unawaited(output.close());
      return output.stream;
    }
    final model = _network.model;
    if (model != null) {
      _frames = _network.scheduler.every(RobotModel.cameraInterval, () {
        final part = model.nextCameraPart();
        if (part != null && output.hasListener) output.add(part);
      });
    }
    return output.stream;
  }

  void deliver(List<int> bytes) => _output!.add(Uint8List.fromList(bytes));

  /// The robot ends the stream.
  void drop() {
    _frames?.cancel();
    unawaited(_output!.close());
  }
}

class FakeDatagramSink implements DatagramSink {
  FakeDatagramSink(this._network);

  final FakeNetwork _network;
  final sent = <(int, Uint8List)>[];
  ({String host, int port, int localPort})? target;
  bool closed = false;

  @override
  Future<void> open({
    required String host,
    required int port,
    required int localPort,
  }) async {
    if (_network.failDatagramOpen) throw const DatagramException('port taken');
    target = (host: host, port: port, localPort: localPort);
  }

  @override
  void send(Uint8List packet) {
    if (_network.failDatagrams) throw const DatagramException('fake');
    sent.add((_network.clock.elapsed.inMilliseconds, packet));
    _network.model?.receiveAudio(packet);
  }

  @override
  void close() => closed = true;
}
