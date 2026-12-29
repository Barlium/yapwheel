import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/camera/camera_link.dart';
import 'package:yapwheel/core/sim/robot_model.dart';
import 'package:yapwheel/core/sim/robot_simulator.dart';
import 'package:yapwheel/platform/io/http_camera_source.dart';
import 'package:yapwheel/platform/io/system_time.dart';

import '../support/scenes.dart';

SystemScheduler _scheduler() => const SystemScheduler();

void main() {
  late RobotModel model;
  late RobotSimulator robot;
  late CameraIsolate camera;
  final frames = <Uint8List>[];
  final errors = <Object>[];

  setUp(() async {
    frames.clear();
    errors.clear();
    model = RobotModel(SystemClock(), frames: practiceFrames(count: 1));
    robot = RobotSimulator(model, const SystemScheduler());
    await robot.start();
    camera = CameraIsolate(
      createSource: HttpCameraSource.create,
      createScheduler: _scheduler,
    )..frames.listen(frames.add, onError: errors.add);
  });
  tearDown(() async {
    await camera.dispose();
    await robot.close();
  });

  Future<void> until(bool Function() condition) async {
    final watch = Stopwatch()..start();
    while (!condition()) {
      if (watch.elapsed > const Duration(seconds: 8)) fail('timed out');
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  test('F-13 freezes, breaks, and the picture comes back', () async {
    camera.open('127.0.0.1', robot.cameraPort);
    await until(() => frames.length >= 5);
    expect(frames.first, practiceFrames(count: 1).single);
    model.cameraFrozen = true;
    await until(() => errors.isNotEmpty);
    model.cameraFrozen = false;
    frames.clear();
    await until(() => frames.length >= 5);
  });

  test('closing before the isolate is up delivers nothing', () async {
    camera
      ..open('127.0.0.1', robot.cameraPort)
      ..close();
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(frames, isEmpty);
  });

  test('fragmented and broken pictures do not pile up memory', () async {
    robot.fragment = true;
    model.brokenFrames = true;
    camera.open('127.0.0.1', robot.cameraPort);
    await until(() => frames.length >= 20);
    final before = ProcessInfo.currentRss;
    var count = frames.length;
    // The full two minutes run in tool/soak_test.dart, a short stretch is
    // enough here.
    final end = Stopwatch()..start();
    while (end.elapsed < const Duration(seconds: 3)) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      count += frames.length;
      frames.clear();
    }
    expect(count, greaterThan(40));
    expect(errors, isEmpty);
    expect(ProcessInfo.currentRss - before, lessThan(150 << 20));
  });
}
