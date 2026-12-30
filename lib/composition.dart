import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'config/app_links.dart';
import 'core/camera/camera_link.dart';
import 'core/control/control_isolate.dart';
import 'core/control/link_state.dart';
import 'core/ports/gateways.dart';
import 'core/protocol/protocol_constants.dart';
import 'data/settings_repository.dart';
import 'platform/device_channel.dart';
import 'platform/io/channel_audio_decoder.dart';
import 'platform/io/file_sound_store.dart';
import 'platform/io/http_camera_source.dart';
import 'platform/io/system_time.dart';
import 'platform/io/tcp_control_transport.dart';
import 'platform/io/udp_datagram_sink.dart';
import 'platform/network_channel.dart';
import 'platform/phone_feedback.dart';
import 'platform/phone_gateways.dart';
import 'platform/preferences_store.dart';
import 'platform/record_mic_source.dart';
import 'platform/simulated_robot.dart';
import 'session/robot_session.dart';
import 'session/session_ports.dart';

/// Everything the app needs. The only place where the parts are put together;
/// tests build their own.
class AppServices {
  AppServices({
    required this.settings,
    required this.urls,
    required this.share,
    required this.repository,
    required SessionPorts ports,
  }) : session = RobotSession(ports, settings);

  /// The real phone. [endpointOf] leads a test to the simulator.
  factory AppServices.device({
    RobotEndpoint Function(String host)? endpointOf,
  }) {
    final isIos = defaultTargetPlatform == TargetPlatform.iOS;
    return AppServices(
      settings: SettingsRepository(PreferencesStore()),
      urls: const BrowserUrlOpener(),
      share: const SystemShare(),
      repository: AppLinks.repository,
      ports: SessionPorts(
        clock: SystemClock(),
        scheduler: const SystemScheduler(),
        control: ControlIsolate(
          const IsolateEnvironment(
            createTransport: TcpControlTransport.create,
            createClock: SystemClock.new,
            createScheduler: SystemScheduler.new,
          ),
        ),
        camera: CameraIsolate(
          createSource: HttpCameraSource.create,
          createScheduler: SystemScheduler.new,
        ),
        binder: isIos ? const SystemNetworkBinder() : ChannelNetworkBinder(),
        tilt: const SensorTiltSource(),
        haptics: const SystemHaptics(),
        wakeLock: const SystemWakeLock(),
        screenMode: const SystemScreenMode(),
        createDatagrams: UdpDatagramSink.new,
        microphone: RecordMicSource(),
        permissions: const ChannelPermissionGate(),
        gallery: const GalGallerySink(),
        files: const SystemFilePicker(),
        decoder: ChannelAudioDecoder(getTemporaryDirectory),
        soundStore: FileSoundStore(getApplicationSupportDirectory),
        practice: SimulatedRobot(),
        endpointOf: endpointOf ?? SessionPorts.realRobot,
        connectRetryWindow: isIos
            ? ControlTiming.localNetworkRetryWindow
            : Duration.zero,
        asksForLocalNetwork: isIos,
      ),
    );
  }

  final SettingsRepository settings;
  final UrlOpener urls;
  final ShareGateway share;

  /// The public source code, null when this build does not know it.
  final Uri? repository;
  final RobotSession session;

  void dispose() {
    session.dispose();
    settings.dispose();
  }
}
