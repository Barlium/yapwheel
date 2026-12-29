import 'dart:async';
import 'dart:io';

import 'package:yapwheel/core/camera/camera_link.dart';
import 'package:yapwheel/core/control/control_isolate.dart';
import 'package:yapwheel/core/control/link_event.dart';
import 'package:yapwheel/core/input/drive_command.dart';
import 'package:yapwheel/core/protocol/protocol_constants.dart';
import 'package:yapwheel/core/sim/robot_model.dart';
import 'package:yapwheel/core/sim/robot_simulator.dart';
import 'package:yapwheel/platform/io/http_camera_source.dart';
import 'package:yapwheel/platform/io/system_time.dart';
import 'package:yapwheel/platform/io/tcp_control_transport.dart';

SystemScheduler _scheduler() => const SystemScheduler();

/// Two minutes of cut up messages, noise and broken pictures over real sockets.
/// Fails on errors, locks or growing memory. Run: dart run tool/soak_test.dart
Future<void> main() async {
  const duration = Duration(minutes: 2);
  const allowedGrowth = 60 << 20;
  final frames = [
    for (final file in Directory('assets/practice').listSync().take(8))
      (file as File).readAsBytesSync(),
  ];
  final model = RobotModel(SystemClock(), frames: frames)
    ..noisyStatus = true
    ..brokenFrames = true;
  final robot = RobotSimulator(model, const SystemScheduler())..fragment = true;
  await robot.start();
  final problems = <String>[];
  var statusCount = 0, frameCount = 0, gesture = 1;

  final control = ControlIsolate(
    const IsolateEnvironment(
      createTransport: TcpControlTransport.create,
      createClock: SystemClock.new,
      createScheduler: _scheduler,
    ),
  );
  control.events.listen((event) {
    if (event is LinkStatus) statusCount++;
    if (event is LinkLocked) problems.add('locked: ${event.reason.name}');
    if (event is LinkClosed) problems.add('closed: ${event.error}');
  });
  final camera =
      CameraIsolate(
          createSource: HttpCameraSource.create,
          createScheduler: _scheduler,
        )
        ..frames.listen(
          (_) => frameCount++,
          onError: (Object e) => problems.add('$e'),
        );

  control.connect(
    1,
    '127.0.0.1',
    robot.controlPort,
    const Duration(seconds: 3),
  );
  camera.open('127.0.0.1', robot.cameraPort);
  final heartbeat = Timer.periodic(ControlTiming.heartbeatInterval, (timer) {
    if (timer.tick % 50 == 0) gesture++;
    final speed = timer.tick % 31;
    control.heartbeat(
      DriveCommand(throttle: speed, steering: -speed, gesture: gesture),
    );
  });

  await Future<void>.delayed(const Duration(seconds: 20));
  final before = ProcessInfo.currentRss;
  await Future<void>.delayed(duration - const Duration(seconds: 20));
  final growth = ProcessInfo.currentRss - before;
  heartbeat.cancel();
  problems.addAll(model.errors);
  if (growth > allowedGrowth) problems.add('memory grew by $growth bytes');
  stdout.writeln(
    'status=$statusCount frames=$frameCount packets=${model.commands.length} '
    'memory=${growth >> 20} MiB problems=$problems',
  );
  await camera.dispose();
  await control.dispose();
  await robot.close();
  exit(problems.isEmpty ? 0 : 1);
}
