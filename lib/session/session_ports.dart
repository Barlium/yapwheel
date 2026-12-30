import '../core/camera/camera_link.dart';
import '../core/control/control_link.dart';
import '../core/control/link_state.dart';
import '../core/ports/audio_decoder.dart';
import '../core/ports/datagram_sink.dart';
import '../core/ports/gateways.dart';
import '../core/ports/mic_source.dart';
import '../core/ports/network_binder.dart';
import '../core/ports/permission_gate.dart';
import '../core/ports/practice_robot.dart';
import '../core/ports/stores.dart';
import '../core/ports/tilt_source.dart';
import '../core/ports/time.dart';
import 'wav_converter.dart';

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
    required this.createDatagrams,
    required this.microphone,
    required this.permissions,
    required this.gallery,
    required this.files,
    required this.decoder,
    required this.soundStore,
    required this.practice,
    this.endpointOf = realRobot,
    this.convertWav = convertWavInIsolate,
    this.connectRetryWindow = Duration.zero,
    this.asksForLocalNetwork = false,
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
  final DatagramSinkFactory createDatagrams;
  final MicSource microphone;
  final PermissionGate permissions;
  final GallerySink gallery;
  final FilePickerGateway files;
  final AudioDecoder decoder;
  final SoundStore soundStore;
  final PracticeRobot practice;

  /// Where a robot with this address listens. Only tests use other ports.
  final RobotEndpoint Function(String host) endpointOf;

  static RobotEndpoint realRobot(String host) => RobotEndpoint(host: host);
  final WavConverter convertWav;

  /// See `ControlSession.retryWindow`.
  final Duration connectRetryWindow;

  /// iOS asks for the local network at the first attempt. That question must
  /// not come out of nowhere, so the app waits until the user connects.
  final bool asksForLocalNetwork;
}
