import 'dart:math';

import '../ports/tilt_source.dart';
import 'drive_command.dart';
import 'joystick_mapper.dart';
import 'tilt_mapper.dart';

enum DriveDirection { forward, backward, left, right }

/// Speed and direction settings, applied to every kind of control.
class DriveTuning {
  const DriveTuning({
    this.strength = 6,
    this.limit = 31,
    this.invertThrottle = false,
    this.invertSteering = false,
  });

  final int strength;
  final int limit;
  final bool invertThrottle;
  final bool invertSteering;

  int get effectiveStrength => min(strength, limit);
}

/// Collects fingers, keys and tilt and turns them into one [command].
///
/// Everything that is released, cancelled or blocked has to go down again
/// before it counts. That keeps SAFE-4 and SAFE-5 in one place.
class DriveInput {
  DriveInput({required this.onChange});

  /// Called right after [command] may have changed.
  final void Function() onChange;

  final _arrows = <int, DriveDirection>{};
  final _keys = <DriveDirection>{};
  final _tilt = TiltMapper();
  DriveTuning _tuning = const DriveTuning();
  bool _enabled = false;
  int _gesture = 0;
  int? _stickPointer;
  StickPosition _stick = (x: 0, y: 0);
  int? _tiltPointer;
  ({double throttle, double steering}) _tiltAxes = (throttle: 0, steering: 0);

  /// While false, nothing can go down.
  bool get enabled => _enabled;
  set enabled(bool value) {
    _enabled = value;
    if (!value) cancelAll();
  }

  set tuning(DriveTuning value) {
    _tuning = value;
    onChange();
  }

  bool get isTilting => _tiltPointer != null;

  /// Position of the knob, straight from the finger.
  StickPosition get stick => _stick;

  Set<DriveDirection> get heldDirections => {..._arrows.values, ..._keys};

  bool get isActive =>
      _stickPointer != null || isTilting || heldDirections.isNotEmpty;

  /// Only the first finger moves the stick, further ones are ignored.
  bool stickDown(int pointer, double x, double y) {
    if (!_enabled || _stickPointer != null) return false;
    _stickPointer = pointer;
    _gesture++;
    stickMove(pointer, x, y);
    return true;
  }

  void stickMove(int pointer, double x, double y) {
    if (pointer != _stickPointer) return;
    _stick = JoystickMapper.limit(x, y);
    onChange();
  }

  bool arrowDown(int pointer, DriveDirection direction) {
    if (!_enabled) return false;
    _arrows[pointer] = direction;
    _gesture++;
    onChange();
    return true;
  }

  void keyDown(DriveDirection direction) {
    if (!_enabled || !_keys.add(direction)) return;
    _gesture++;
    onChange();
  }

  void keyUp(DriveDirection direction) {
    if (_keys.remove(direction)) onChange();
  }

  bool tiltDown(int pointer) {
    if (!_enabled || _tiltPointer != null) return false;
    _tiltPointer = pointer;
    _gesture++;
    _tilt.reset();
    onChange();
    return true;
  }

  void tiltReading(TiltReading reading, int quarterTurns) {
    if (!isTilting) return;
    _tiltAxes = _tilt.update(reading, quarterTurns);
    onChange();
  }

  /// A finger went up or was cancelled.
  void release(int pointer) {
    if (pointer == _stickPointer) {
      _clearStick();
    } else if (pointer == _tiltPointer) {
      _clearTilt();
    } else if (_arrows.remove(pointer) == null) {
      return;
    }
    onChange();
  }

  void cancelAll() {
    _clearStick();
    _clearTilt();
    _arrows.clear();
    _keys.clear();
    onChange();
  }

  DriveCommand get command {
    if (!isActive) return DriveCommand.neutral(gesture: _gesture);
    final stick = JoystickMapper.withDeadZone(_stick.x, _stick.y);
    final held = heldDirections;
    int axis(DriveDirection plus, DriveDirection minus) =>
        (held.contains(plus) ? 1 : 0) - (held.contains(minus) ? 1 : 0);
    final throttle =
        -stick.y +
        _tiltAxes.throttle +
        axis(DriveDirection.forward, DriveDirection.backward);
    final steering =
        stick.x +
        _tiltAxes.steering +
        axis(DriveDirection.right, DriveDirection.left);
    int scale(double value, bool invert) {
      final size = (value.clamp(-1, 1) * _tuning.effectiveStrength).round();
      return invert ? -size : size;
    }

    return DriveCommand(
      throttle: scale(throttle, _tuning.invertThrottle),
      steering: scale(steering, _tuning.invertSteering),
      gesture: _gesture,
    );
  }

  void _clearStick() {
    _stickPointer = null;
    _stick = (x: 0, y: 0);
  }

  void _clearTilt() {
    _tiltPointer = null;
    _tiltAxes = (throttle: 0, steering: 0);
  }
}
