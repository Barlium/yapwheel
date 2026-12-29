import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/input/drive_command.dart';
import 'package:yapwheel/core/input/drive_input.dart';
import 'package:yapwheel/core/input/joystick_mapper.dart';
import 'package:yapwheel/core/input/tilt_mapper.dart';
import 'package:yapwheel/core/ports/tilt_source.dart';

void main() {
  late DriveInput input;
  late int changes;
  setUp(() {
    changes = 0;
    input = DriveInput(onChange: () => changes++)..enabled = true;
  });
  (int, int) axes() => (input.command.throttle, input.command.steering);

  group('joystick', () {
    test('N-01 up is forwards, right is right, full strength at the edge', () {
      input.stickDown(1, 0, -1);
      expect(axes(), (6, 0));
      input.stickMove(1, 1, 0);
      expect(axes(), (0, 6));
      input.stickMove(1, 0, 1);
      expect(axes(), (-6, 0));
      input.stickMove(1, -1, 0);
      expect(axes(), (0, -6));
    });

    test('N-01 a finger outside is limited to the circle', () {
      input.stickDown(1, 3, -3);
      expect(input.stick.x, closeTo(sqrt1_2, 1e-9));
      expect(axes(), (4, 4));
    });

    test('N-01 dead zone of 8 %, then linear', () {
      expect(JoystickMapper.withDeadZone(.08, 0), (x: 0.0, y: 0.0));
      expect(JoystickMapper.withDeadZone(.081, 0).x, closeTo(.00109, 1e-5));
      expect(JoystickMapper.withDeadZone(.54, 0).x, closeTo(.5, 1e-9));
      expect(JoystickMapper.withDeadZone(0, -1).y, closeTo(-1, 1e-9));
    });

    test('N-01 a second finger is ignored', () {
      input.stickDown(1, 0, -1);
      expect(input.stickDown(2, 0, 1), isFalse);
      input
        ..stickMove(2, 0, 1)
        ..release(2);
      expect(axes(), (6, 0));
      input.release(1);
      expect(axes(), (0, 0));
    });
  });

  group('arrows and keys', () {
    test('F-05 opposite directions cancel out, like in the original', () {
      input
        ..arrowDown(1, DriveDirection.forward)
        ..arrowDown(2, DriveDirection.backward)
        ..arrowDown(3, DriveDirection.left);
      expect(axes(), (0, -6));
      input.release(2);
      expect(axes(), (6, -6));
      input.cancelAll();
      expect(axes(), (0, 0));
      expect(input.isActive, isFalse);
    });

    test('F-06 keys combine with touch', () {
      input
        ..arrowDown(1, DriveDirection.forward)
        ..keyDown(DriveDirection.right)
        ..keyDown(DriveDirection.right);
      expect(axes(), (6, 6));
      input.keyDown(DriveDirection.forward);
      expect(axes(), (6, 6), reason: 'the same direction does not add up');
      input
        ..release(1)
        ..keyUp(DriveDirection.right)
        ..keyUp(DriveDirection.right);
      expect(axes(), (6, 0));
    });

    test('F-06 keys together with the joystick stay in range', () {
      input
        ..tuning = const DriveTuning(strength: 31)
        ..stickDown(1, 0, -1)
        ..keyDown(DriveDirection.forward);
      expect(axes(), (31, 0));
    });
  });

  group('tuning', () {
    test('N-07 the limit wins over the speed', () {
      input
        ..tuning = const DriveTuning(strength: 20, limit: 9)
        ..arrowDown(1, DriveDirection.forward);
      expect(axes(), (9, 0));
    });

    test('N-08 inverts throttle and steering separately', () {
      input
        ..arrowDown(1, DriveDirection.forward)
        ..arrowDown(2, DriveDirection.right)
        ..tuning = const DriveTuning(invertThrottle: true);
      expect(axes(), (-6, 6));
      input.tuning = const DriveTuning(invertSteering: true);
      expect(axes(), (6, -6));
    });
  });

  test('SAFE-4 nothing goes down while disabled, held fingers are lost', () {
    input
      ..stickDown(1, 0, -1)
      ..enabled = false;
    expect(axes(), (0, 0));
    expect(input.stickDown(2, 0, -1), isFalse);
    expect(input.arrowDown(3, DriveDirection.left), isFalse);
    expect(input.tiltDown(4), isFalse);
    input
      ..keyDown(DriveDirection.left)
      ..enabled = true
      ..stickMove(1, 0, -1);
    expect(axes(), (0, 0));
    final before = input.command.gesture;
    input.stickDown(5, 0, -1);
    expect(axes(), (6, 0));
    expect(input.command.gesture, greaterThan(before));
  });

  test('SAFE-10 a command outside the range throws', () {
    expect(
      () => DriveCommand(throttle: 32, steering: 0, gesture: 1),
      throwsArgumentError,
    );
    expect(const DriveCommand.neutral().isNeutral, isTrue);
  });

  test('releasing an unknown finger changes nothing', () {
    input.release(99);
    input.stickMove(99, 1, 1);
    input.tiltReading(const TiltReading(0, 0, 9), 0);
    expect(changes, 0);
  });

  group('tilt', () {
    /// Pose of a phone in screen coordinates: [pitch] 90 is upright, 0 flat.
    /// [right] lowers the right edge.
    TiltReading pose(double pitch, double right, int turns) {
      final p = pitch * pi / 180, r = right * pi / 180;
      final x = -sin(r), y = sin(p) * cos(r), z = cos(p) * cos(r);
      return switch (turns) {
        1 => TiltReading(y * 9.8, -x * 9.8, z * 9.8),
        2 => TiltReading(-x * 9.8, -y * 9.8, z * 9.8),
        3 => TiltReading(-y * 9.8, x * 9.8, z * 9.8),
        _ => TiltReading(x * 9.8, y * 9.8, z * 9.8),
      };
    }

    ({double throttle, double steering}) settled(
      double pitch,
      double right, {
      int turns = 0,
      double zero = 45,
    }) {
      final mapper = TiltMapper()..update(pose(zero, 0, turns), turns);
      var result = (throttle: 0.0, steering: 0.0);
      for (var i = 0; i < 60; i++) {
        result = mapper.update(pose(zero + pitch, right, turns), turns);
      }
      return result;
    }

    for (var turns = 0; turns < 4; turns++) {
      test('N-02 all directions with the screen turned $turns times', () {
        expect(settled(-25, 0, turns: turns).throttle, closeTo(1, .01));
        expect(settled(25, 0, turns: turns).throttle, closeTo(-1, .01));
        expect(settled(0, 25, turns: turns).steering, closeTo(1, .01));
        expect(settled(0, -25, turns: turns).steering, closeTo(-1, .01));
      });
    }

    test('N-02 dead zone of 4 degrees, half way at 14.5', () {
      expect(settled(-3.9, 3.9), (throttle: 0.0, steering: 0.0));
      expect(settled(-14.5, 0).throttle, closeTo(.5, .01));
      expect(settled(-60, 0).throttle, 1);
    });

    test('N-02 the pose when pressing is the zero point', () {
      for (final zero in [0.0, 30.0, 90.0, 175.0]) {
        expect(settled(0, 0, zero: zero), (throttle: 0.0, steering: 0.0));
        expect(settled(-25, 0, zero: zero).throttle, closeTo(1, .01));
      }
    });

    test('N-02 trembling is smoothed', () {
      final mapper = TiltMapper()..update(pose(45, 0, 0), 0);
      for (var i = 0; i < 40; i++) {
        final shake = i.isEven ? 5.0 : -5.0;
        final axes = mapper.update(pose(45 + shake, shake, 0), 0);
        expect(axes, (throttle: 0.0, steering: 0.0));
      }
      expect(mapper.update(const TiltReading(0, 0, 0), 0), (
        throttle: 0.0,
        steering: 0.0,
      ));
    });

    test('N-02 drives only while the button is held', () {
      input.tiltReading(pose(45, 0, 0), 0);
      expect(axes(), (0, 0));
      input.tiltDown(1);
      expect(input.tiltDown(2), isFalse);
      input.tiltReading(pose(45, 0, 0), 0);
      for (var i = 0; i < 60; i++) {
        input.tiltReading(pose(15, 0, 0), 0);
      }
      expect(axes(), (6, 0));
      input.release(1);
      expect(axes(), (0, 0));
    });
  });
}
