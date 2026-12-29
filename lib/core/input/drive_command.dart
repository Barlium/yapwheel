import '../protocol/protocol_constants.dart';

/// What the user wants right now.
class DriveCommand {
  /// SAFE-10: throws for axes outside -31 to 31.
  DriveCommand({
    required this.throttle,
    required this.steering,
    required this.gesture,
  }) {
    for (final axis in [throttle, steering]) {
      if (axis.abs() > ControlLayout.maxAxis) {
        throw ArgumentError.value(axis, 'axis', 'Must be -31 to 31');
      }
    }
  }

  const DriveCommand.neutral({this.gesture = 0}) : throttle = 0, steering = 0;

  final int throttle;
  final int steering;

  /// Grows each time a finger or key goes down. After a lock only a gesture
  /// that started later may move the robot (SAFE-4).
  final int gesture;

  bool get isNeutral => throttle == 0 && steering == 0;
}
