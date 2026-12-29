import 'dart:math';

/// Position of the stick, x to the right and y down, each from -1 to 1.
typedef StickPosition = ({double x, double y});

abstract final class JoystickMapper {
  static const deadZone = .08;

  /// Keeps the stick inside the unit circle.
  static StickPosition limit(double x, double y) {
    final distance = sqrt(x * x + y * y);
    if (distance <= 1) return (x: x, y: y);
    return (x: x / distance, y: y / distance);
  }

  /// Zero inside the dead zone, then linear up to the edge.
  static StickPosition withDeadZone(double x, double y) {
    final stick = limit(x, y);
    final distance = sqrt(stick.x * stick.x + stick.y * stick.y);
    if (distance <= deadZone) return (x: 0, y: 0);
    final scale = (distance - deadZone) / (1 - deadZone) / distance;
    return (x: stick.x * scale, y: stick.y * scale);
  }
}
