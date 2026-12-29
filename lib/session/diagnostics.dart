import 'dart:typed_data';

import '../core/audio/audio_controller.dart';
import '../core/control/link_state.dart';
import '../core/protocol/control_packet.dart';
import '../core/protocol/protocol_constants.dart';
import '../core/protocol/status_parser.dart';
import 'robot_session.dart';

/// Real values of the running session at one moment.
class Diagnostics {
  Diagnostics.of(RobotSession session)
    : phase = session.link.phase,
      endpoint =
          session.control.endpoint ??
          RobotEndpoint(host: session.settings.value.host),
      status = session.control.lastStatus,
      statusAge = session.control.statusAge,
      isStatusFresh = session.control.isStatusFresh,
      isCameraOpen = session.camera.isOpen,
      framesPerSecond = session.camera.framesPerSecond,
      activity = session.audio.controller.activity,
      lastSent = session.control.lastSent,
      messages = [
        for (final (source, text) in [
          ('control', session.control.lastError),
          ('camera', session.camera.lastError),
          ('audio', session.audio.controller.lastError),
          ('settings', session.settings.lastError),
        ])
          if (text.isNotEmpty) '$source: $text',
      ];

  final LinkPhase phase;
  final RobotEndpoint endpoint;
  final RobotStatus? status;
  final Duration? statusAge;
  final bool isStatusFresh;
  final bool isCameraOpen;
  final int framesPerSecond;
  final AudioActivity activity;
  final Uint8List? lastSent;

  /// Raw errors, only shown here.
  final List<String> messages;

  bool get isConnected => switch (phase) {
    LinkPhase.waitingForStatus || LinkPhase.ready || LinkPhase.locked => true,
    _ => false,
  };

  /// Throttle and steering of [lastSent].
  (int, int)? get lastAxes => switch (lastSent) {
    final packet? => (
      decodeAxis(packet[ControlLayout.throttleIndex]),
      decodeAxis(packet[ControlLayout.steeringIndex]),
    ),
    null => null,
  };

  static String hex(List<int> bytes) => bytes
      .map((byte) => byte.toRadixString(16).padLeft(2, '0').toUpperCase())
      .join(' ');

  /// For sharing. Always English, because it is read by developers.
  String report({required String version, required String platform}) {
    final age = statusAge;
    return [
      'Yapwheel $version on $platform',
      'Connection: ${phase.name}${endpoint.isPractice ? ' (practice)' : ''}',
      'Robot: ${endpoint.host}',
      'TCP ${endpoint.controlPort}, HTTP ${endpoint.cameraPort}, '
          'UDP ${endpoint.audioPort}',
      'Last status: ${age == null ? 'none' : '${age.inMilliseconds} ms ago'}',
      'Status packet: ${status == null ? '-' : hex(status!.bytes)}',
      'Sent packet: ${lastSent == null ? '-' : hex(lastSent!)}',
      'Camera: ${isCameraOpen ? '$framesPerSecond fps' : 'closed'}',
      'Sound: ${activity.name}',
      'Messages:',
      if (messages.isEmpty) '-' else ...messages,
    ].join('\n');
  }
}
