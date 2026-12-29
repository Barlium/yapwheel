import '../control/link_state.dart';

class PracticeException implements Exception {
  const PracticeException(this.detail);

  final String detail;

  @override
  String toString() => 'PracticeException: $detail';
}

/// A robot inside the app, to try everything without a real one.
abstract interface class PracticeRobot {
  /// Throws a [PracticeException].
  Future<RobotEndpoint> start();

  Future<void> stop();
}
