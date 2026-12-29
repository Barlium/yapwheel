import '../ports/control_transport.dart';
import '../protocol/protocol_constants.dart';

enum LinkPhase {
  disconnected,
  connecting,
  waitingForStatus,
  ready,
  locked,
  failed,
}

/// Where the robot is.
class RobotEndpoint {
  const RobotEndpoint({
    required this.host,
    this.controlPort = RobotDefaults.controlPort,
    this.cameraPort = RobotDefaults.cameraPort,
    this.audioPort = RobotDefaults.audioPort,
    this.localAudioPort = RobotDefaults.audioPort,
    this.isPractice = false,
  });

  final String host;
  final int controlPort;
  final int cameraPort;
  final int audioPort;

  /// 8081 on the real robot. 0 picks a free port when the simulator runs on
  /// the same device and already owns the other one.
  final int localAudioPort;

  /// The simulator inside the app. Needs no Wi-Fi.
  final bool isPractice;
}

/// What the screens need to know about the connection.
class LinkState {
  const LinkState(
    this.phase, {
    this.failure,
    this.wasConnected = false,
    this.isSlow = false,
    this.isSilent = false,
  });

  static const disconnected = LinkState(LinkPhase.disconnected);

  final LinkPhase phase;

  /// Set in [LinkPhase.failed].
  final LinkFailureKind? failure;

  /// The cockpit was open before. Together with `connecting` this means the
  /// automatic second try is running.
  final bool wasConnected;

  /// No status for five seconds after connecting.
  final bool isSlow;

  /// Automatic attempt at the start of the app that must not disturb.
  final bool isSilent;

  bool get showsCockpit => switch (phase) {
    LinkPhase.ready || LinkPhase.locked => true,
    LinkPhase.connecting || LinkPhase.waitingForStatus => wasConnected,
    LinkPhase.disconnected || LinkPhase.failed => false,
  };

  bool get isActive =>
      phase != LinkPhase.disconnected && phase != LinkPhase.failed;
}
