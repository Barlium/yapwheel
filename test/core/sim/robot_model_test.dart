import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/protocol/camera_frame.dart';
import 'package:yapwheel/core/protocol/frame_parser.dart';
import 'package:yapwheel/core/protocol/status_parser.dart';
import 'package:yapwheel/core/sim/robot_model.dart';

import '../../support/bytes.dart';
import '../../support/fake_time.dart';
import '../../support/scenes.dart';

void main() {
  const forward = 'aa01000000000000001f00000000000000000000a1bb';
  const right = 'aa0100000000001f00000000000000000000000063bb';

  test('understands packets, also split, and notes the time', () {
    inFakeTime((time) {
      final robot = RobotModel(time);
      final bytes = fromHex(forward + right);
      robot.receiveControl(bytes.sublist(0, 30));
      time.advance(100);
      robot.receiveControl(bytes.sublist(30));
      expect('${robot.commands}', '[31/0 @0ms, 0/31 @100ms]');
      expect(robot.lastCommand!.isNeutral, isFalse);
      expect(robot.errors, isEmpty);
    });
  });

  test('counts wrong marks, checksums and sound sizes', () {
    inFakeTime((time) {
      final robot = RobotModel(time);
      robot.receiveControl(fromHex(forward)..[0] = 0xab);
      robot.receiveControl(fromHex(forward)..[9] = 3);
      robot.receiveAudio(Uint8List(1278));
      expect(robot.errors, [
        'control marks',
        'control checksum',
        'audio packet of 1278 bytes',
      ]);
      expect(robot.lastCommand, isNull);
    });
  });

  test('notices sound that arrives too fast', () {
    inFakeTime((time) {
      final robot = RobotModel(time);
      for (var i = 0; i < 40; i++) {
        robot.receiveAudio(Uint8List(1280));
        time.advance(58);
      }
      expect(robot.errors, isEmpty);
      time.advance(1000);
      for (var i = 0; i < 5; i++) {
        robot.receiveAudio(Uint8List(1280));
      }
      expect(robot.errors, ['audio too fast']);
    });
  });

  test('sends status messages, noisy or not at all', () {
    inFakeTime((time) {
      final robot = RobotModel(time)..battery = 42;
      expect(StatusParser().feed(robot.nextStatus()!).single.battery, 42);
      robot.noisyStatus = true;
      expect(StatusParser().feed(robot.nextStatus()!).single.battery, 42);
      robot.statusPaused = true;
      expect(robot.nextStatus(), isNull);
    });
  });

  test('camera frames are altered like on the robot and follow steering', () {
    inFakeTime((time) {
      final frames = practiceFrames();
      final robot = RobotModel(time, frames: frames);
      Uint8List next() {
        final parsed = FrameParser().feed(robot.nextCameraPart()!).single;
        expect(isScrambledFrame(parsed), isTrue);
        return cleanCameraFrame(parsed);
      }

      expect(next(), frames.first);
      robot.receiveControl(fromHex(right));
      time.advance(1000);
      robot.receiveControl(fromHex(right));
      expect(next(), frames[8]);
      robot.cameraFrozen = true;
      expect(robot.nextCameraPart(), isNull);
    });
  });
}
