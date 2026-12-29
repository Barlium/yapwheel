import '../core/camera/camera_link.dart';
import '../core/control/control_link.dart';
import '../core/ports/gateways.dart';
import '../core/ports/network_binder.dart';
import '../core/ports/tilt_source.dart';
import '../core/ports/time.dart';

/// Everything a [RobotSession] needs from outside.
class SessionPorts {
  const SessionPorts({
    required this.clock,
    required this.scheduler,
    required this.control,
    required this.camera,
    required this.binder,
    required this.tilt,
    required this.haptics,
    required this.wakeLock,
    required this.screenMode,
    this.connectRetryWindow = Duration.zero,
  });

  final MonotonicClock clock;
  final Scheduler scheduler;
  final ControlLink control;
  final CameraLink camera;
  final NetworkBinder binder;
  final TiltSource tilt;
  final Haptics haptics;
  final WakeLock wakeLock;
  final ScreenMode screenMode;

  /// See `ControlSession.retryWindow`.
  final Duration connectRetryWindow;
}
