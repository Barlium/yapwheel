import 'package:flutter/foundation.dart';

import '../core/audio/audio_controller.dart';
import '../core/audio/mic_line.dart';
import '../core/control/control_session.dart';
import '../core/ports/permission_gate.dart';
import '../data/settings_repository.dart';
import 'message_board.dart';
import 'session_ports.dart';

/// Talking and sounds as the screens see them.
class SessionAudio extends ChangeNotifier {
  SessionAudio({
    required SessionPorts ports,
    required ControlSession control,
    required SettingsRepository settings,
    required MessageBoard messages,
  }) : permissions = ports.permissions,
       microphone = MicLine(ports.microphone) {
    controller = AudioController(
      createSink: ports.createDatagrams,
      microphone: microphone,
      clock: ports.clock,
      scheduler: ports.scheduler,
      endpoint: () => control.endpoint,
      isStatusFresh: () => control.isStatusFresh,
      talkLevel: () => settings.value.talkLevel,
      clipLevel: () => settings.value.clipLevel,
      onChange: () {
        if (!_isQuiet) notifyListeners();
      },
      onProblem: (problem) => messages.show(switch (problem) {
        AudioProblem.micDenied => SessionMessage.micDenied,
        AudioProblem.micBusy => SessionMessage.micBusy,
        AudioProblem.micLost => SessionMessage.micLost,
        AudioProblem.sendFailed => SessionMessage.audioSendFailed,
      }),
    );
  }

  final PermissionGate permissions;
  final MicLine microphone;
  late final AudioController controller;

  bool _isAllowed = false;
  bool _isHeld = false;
  bool _isQuiet = false;

  bool get isTalking => controller.activity == AudioActivity.talking;

  /// Name of the running sound.
  String? soundName;

  /// Talks while held. Anything but "granted" means that the user has to be
  /// asked first and then press again.
  Future<PermissionResult> talkDown() async {
    _isHeld = true;
    if (!_isAllowed) {
      final result = await permissions.microphone();
      _isAllowed = result == PermissionResult.granted;
      if (!_isAllowed) {
        _isHeld = false;
        return result;
      }
    }
    // The finger may be gone already.
    if (_isHeld) await controller.startTalking();
    return PermissionResult.granted;
  }

  void talkUp() {
    _isHeld = false;
    controller.stopTalking();
  }

  void stop() {
    _isHeld = false;
    controller.stop();
  }

  /// Ends talking while the button is being removed from the screen.
  void talkUpQuietly() {
    _isQuiet = true;
    talkUp();
    _isQuiet = false;
  }

  @override
  void dispose() {
    _isQuiet = true;
    stop();
    super.dispose();
  }
}
