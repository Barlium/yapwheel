import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/ports/control_transport.dart';
import 'package:yapwheel/core/ports/datagram_sink.dart';
import 'package:yapwheel/core/protocol/camera_frame.dart';
import 'package:yapwheel/core/protocol/control_packet.dart';
import 'package:yapwheel/core/protocol/frame_parser.dart';
import 'package:yapwheel/core/protocol/status_parser.dart';
import 'package:yapwheel/core/sim/robot_model.dart';
import 'package:yapwheel/core/sim/robot_simulator.dart';
import 'package:yapwheel/platform/io/http_camera_source.dart';
import 'package:yapwheel/platform/io/system_time.dart';
import 'package:yapwheel/platform/io/tcp_control_transport.dart';
import 'package:yapwheel/platform/io/udp_datagram_sink.dart';

import '../support/scenes.dart';

void main() {
  const host = '127.0.0.1';
  const timeout = Duration(seconds: 3);
  late RobotModel model;
  late RobotSimulator robot;

  setUp(() async {
    model = RobotModel(SystemClock(), frames: practiceFrames(count: 4));
    robot = RobotSimulator(model, const SystemScheduler());
    await robot.start();
  });
  tearDown(() async {
    await robot.close();
    expect(model.errors, isEmpty);
  });

  Future<TcpControlTransport> connect() async {
    final transport = TcpControlTransport();
    await transport.open(host, robot.controlPort, timeout);
    return transport;
  }

  Future<void> until(bool Function() condition) async {
    final watch = Stopwatch()..start();
    while (!condition()) {
      if (watch.elapsed > const Duration(seconds: 5)) fail('timed out');
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  test('TCP: status arrives in pieces, the last packet gets through', () async {
    robot.fragment = true;
    final transport = await connect();
    final parser = StatusParser();
    final status = await transport.incoming
        .expand(parser.feed)
        .first
        .timeout(timeout);
    expect(status.battery, 60);
    transport.send(buildControlPacket(throttle: 5));
    transport.send(buildControlPacket());
    await transport.close();
    await until(() => model.commands.length == 2);
    expect(model.lastCommand!.isNeutral, isTrue);
  });

  test('TCP: the stream ends when the robot hangs up', () async {
    final transport = await connect();
    final ended = transport.incoming.drain<void>().then(
      (_) => 'closed',
      onError: (Object error) => (error as LinkException).kind.name,
    );
    await until(() => true);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    robot.dropControl();
    expect(await ended.timeout(timeout), 'closed');
    await transport.close();
    expect(
      () => transport.send(buildControlPacket()),
      throwsA(isA<LinkException>()),
    );
  });

  test('TCP: a busy robot turns the second connection away', () async {
    robot.singleClient = true;
    final first = await connect();
    await first.incoming.first.timeout(timeout);
    final second = await connect();
    final bytes = await second.incoming
        .handleError((Object _) {})
        .length
        .timeout(timeout);
    expect(bytes, 0);
    await first.close();
    await second.close();
  });

  test('TCP: a closed port is reported as refused', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = server.port;
    await server.close();
    await expectLater(
      TcpControlTransport().open(host, port, timeout),
      throwsA(
        isA<LinkException>().having(
          (error) => error.kind,
          'kind',
          LinkFailureKind.refused,
        ),
      ),
    );
    await TcpControlTransport().close();
  });

  test('error numbers of Android and iOS map to reasons', () {
    LinkFailureKind kind(int code) =>
        classifySocketError(SocketException('', osError: OSError('', code)));
    expect([kind(61), kind(111)], everyElement(LinkFailureKind.refused));
    expect([kind(65), kind(101)], everyElement(LinkFailureKind.unreachable));
    expect([kind(1), kind(13)], everyElement(LinkFailureKind.permission));
    expect([kind(60), kind(110)], everyElement(LinkFailureKind.timeout));
    expect(kind(9999), LinkFailureKind.other);
    expect(
      classifySocketError(const SocketException('timed out')),
      LinkFailureKind.timeout,
    );
  });

  test('HTTP: pictures arrive as on the robot', () async {
    robot.fragment = true;
    final parser = FrameParser();
    final frame = await HttpCameraSource()
        .open(host, robot.cameraPort)
        .expand(parser.feed)
        .first
        .timeout(timeout);
    expect(cleanCameraFrame(frame), practiceFrames(count: 1).single);
  });

  test('HTTP: the stream ends when the camera stops', () async {
    final done = HttpCameraSource()
        .open(host, robot.cameraPort)
        .handleError((Object _) {})
        .length;
    await Future<void>.delayed(const Duration(milliseconds: 200));
    robot.dropCamera();
    expect(await done.timeout(timeout), greaterThan(0));
  });

  test('HTTP: a status other than 200 is an error', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) {
      request.response.statusCode = 404;
      unawaited(request.response.close());
    });
    await expectLater(
      HttpCameraSource().open(host, server.port).first,
      throwsA(isA<CameraStreamException>()),
    );
    await server.close(force: true);
  });

  test('HTTP: other paths do not exist', () async {
    final client = HttpClient();
    final request = await client.get(host, robot.cameraPort, '/other');
    expect((await request.close()).statusCode, 404);
    client.close();
  });

  test('UDP: sound arrives, a taken port is reported', () async {
    final sink = UdpDatagramSink();
    await sink.open(host: host, port: robot.audioPort, localPort: 0);
    sink.send(Uint8List(1280));
    await until(() => model.audioPackets.length == 1);
    sink.close();
    await expectLater(
      UdpDatagramSink().open(
        host: host,
        port: robot.audioPort,
        localPort: robot.audioPort,
      ),
      throwsA(isA<DatagramException>()),
    );
  });

  test('a taken port stops the simulator from starting', () async {
    final other = RobotSimulator(model, const SystemScheduler());
    await expectLater(
      other.start(controlPort: robot.controlPort),
      throwsA(isA<SocketException>()),
    );
  });
}
