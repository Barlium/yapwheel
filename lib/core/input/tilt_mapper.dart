import 'dart:math';

import '../ports/tilt_source.dart';

/// Turns the pose of the device into driving. The pose at the first reading
/// after [reset] counts as standing still.
class TiltMapper {
  static const fullTilt = 25.0;
  static const deadZone = 4.0;

  /// Share of a new reading, against trembling hands.
  static const _smoothing = .3;

  double? _pitch, _roll;
  double _zeroPitch = 0, _zeroRoll = 0;

  void reset() => _pitch = _roll = null;

  /// Throttle and steering from -1 to 1.
  ({double throttle, double steering}) update(
    TiltReading reading,
    int quarterTurns,
  ) {
    final (x, y) = switch (quarterTurns % 4) {
      1 => (-reading.y, reading.x),
      2 => (-reading.x, -reading.y),
      3 => (reading.y, -reading.x),
      _ => (reading.x, reading.y),
    };
    final length = sqrt(x * x + y * y + reading.z * reading.z);
    if (length == 0) return (throttle: 0, steering: 0);
    // Upright is 90 degrees, flat is 0. Tipping the top away lowers it.
    final pitch = atan2(y, reading.z) * 180 / pi;
    // Lowering the right edge makes this negative.
    final roll = asin((x / length).clamp(-1, 1)) * 180 / pi;

    final lastPitch = _pitch, lastRoll = _roll;
    if (lastPitch == null || lastRoll == null) {
      _pitch = _zeroPitch = pitch;
      _roll = _zeroRoll = roll;
      return (throttle: 0, steering: 0);
    }
    _pitch = lastPitch + _smoothing * _turn(lastPitch, pitch);
    _roll = lastRoll + _smoothing * (roll - lastRoll);
    return (
      throttle: _scale(_turn(_pitch!, _zeroPitch)),
      steering: _scale(_zeroRoll - _roll!),
    );
  }

  /// Shortest way from one angle to another.
  static double _turn(double from, double to) => (to - from + 540) % 360 - 180;

  static double _scale(double degrees) {
    final size = degrees.abs();
    if (size <= deadZone) return 0;
    final share = min(1.0, (size - deadZone) / (fullTilt - deadZone));
    return share * degrees.sign;
  }
}
