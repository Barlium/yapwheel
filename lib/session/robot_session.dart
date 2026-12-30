import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/control/control_session.dart';
import '../core/control/link_state.dart';
import '../core/input/drive_input.dart';
import '../core/ports/gateways.dart';
import '../core/ports/practice_robot.dart';
import '../core/ports/tilt_source.dart';
import '../core/ports/time.dart';
import '../data/settings_repository.dart';
import '../data/sound_repository.dart';
import 'camera_feed.dart';
import 'message_board.dart';
import 'session_audio.dart';
import 'session_ports.dart';
import 'sound_library.dart';

/// Connects the logic with the screens. Notifies when the connection state
/// changes. Faster things have their own listenables, so the picture or the
/// joystick never rebuild a whole screen.
class RobotSession extends ChangeNotifier {
  RobotSession(this._ports, this.settings)
    : messages = MessageBoard(_ports.scheduler),
      camera = CameraFeed(link: _ports.camera, clock: _ports.clock) {
    input = DriveInput(onChange: _inputChanged);
    control = ControlSession(
      link: _ports.control,
      binder: _ports.binder,
      clock: _ports.clock,
      scheduler: _ports.scheduler,
      retryWindow: _ports.connectRetryWindow,
      command: () => input.command,
      onState: _stateChanged,
      onTelemetry: telemetry.notify,
    );
    audio = SessionAudio(
      ports: _ports,
      control: control,
      settings: settings,
      messages: messages,
    );
    sounds = SoundLibrary(
      repository: SoundRepository(_ports.soundStore),
      files: _ports.files,
      convert: _ports.convertWav,
      decoder: _ports.decoder,
      audio: audio,
    );
    settings.addListener(_applySettings);
    _applySettings();
  }

  /// Battery, Wi-Fi and the age of the picture change this often at most.
  static const _tickInterval = Duration(milliseconds: 250);

  final SessionPorts _ports;
  final SettingsRepository settings;
  final CameraFeed camera;
  final MessageBoard messages;
  final telemetry = Pulse();

  /// Fires with every movement of a control.
  final controls = Pulse();
  late final DriveInput input;
  late final ControlSession control;
  late final SessionAudio audio;
  late final SoundLibrary sounds;
  StreamSubscription<TiltReading>? _tilt;
  ScheduledTask? _ticker;
  LinkPhase _lastPhase = LinkPhase.disconnected;
  bool _inBackground = false;
  bool _isLeaving = false;
  bool _isPracticeRunning = false;

  LinkState get link => control.state;
  bool get isPractice => control.endpoint?.isPractice ?? false;

  Future<void> connect({bool silent = false}) =>
      connectTo(_ports.endpointOf(settings.value.host), silent: silent);

  Future<void> connectTo(RobotEndpoint endpoint, {bool silent = false}) =>
      control.connect(endpoint, silent: silent);

  /// One quiet attempt when the app starts.
  Future<void> autoConnect() async {
    final values = settings.value;
    final wouldAsk = _ports.asksForLocalNetwork && !values.hasConnected;
    if (values.autoConnect && !wouldAsk) await connect(silent: true);
  }

  /// N-09: drives the simulator inside the app. False when it cannot start.
  Future<bool> startPractice() async {
    await disconnect();
    try {
      final endpoint = await _ports.practice.start();
      _isPracticeRunning = true;
      await connectTo(endpoint);
      return true;
    } on PracticeException catch (error) {
      control.lastError = '$error';
      return false;
    }
  }

  /// False where the system does not allow it.
  Future<bool> openWifiSettings() => _ports.binder.openWifiSettings();

  Future<void> disconnect() async {
    stopAll(vibrate: false);
    await control.disconnect();
  }

  /// SAFE-5: axes to 0/0 now. Used when leaving the cockpit, changing the mode
  /// and rotating.
  void halt() {
    input.cancelAll();
    control.stop();
  }

  /// SAFE-7: the stop button.
  void stopAll({bool vibrate = true}) {
    halt();
    audio.stop();
    if (vibrate && settings.value.haptics) _ports.haptics.medium();
  }

  /// SAFE-6: anything but the foreground stops everything.
  void appStateChanged({required bool resumed, required bool hidden}) {
    if (!resumed) {
      stopAll(vibrate: false);
      sounds.recorder.stop();
    }
    if (hidden && !_inBackground) {
      _inBackground = true;
      camera.close();
    } else if (resumed && _inBackground) {
      _inBackground = false;
      _followCamera();
    }
  }

  /// A finger touched one of the controls.
  void touched({required bool accepted}) {
    if (accepted && settings.value.haptics) _ports.haptics.light();
  }

  /// Follows the sensor only while the tilt button is held.
  void tiltDown(int pointer) {
    final accepted = input.tiltDown(pointer);
    touched(accepted: accepted);
    if (accepted) unawaited(_followTilt());
  }

  /// Keeps the screen on and hides the system bars while driving.
  void cockpitShown({required bool visible}) {
    if (!visible) {
      // The controls are being removed and must not rebuild any more.
      _isLeaving = true;
      halt();
      audio.talkUpQuietly();
      _isLeaving = false;
    }
    unawaited(_ports.screenMode.immersive(enabled: visible));
    unawaited(visible ? _ports.wakeLock.enable() : _ports.wakeLock.disable());
  }

  /// N-06: the original JPEG of the camera, not a screenshot.
  Future<void> takePhoto() async {
    final jpeg = camera.lastJpeg;
    if (jpeg == null) return;
    try {
      await _ports.gallery.saveJpeg(jpeg);
      messages.show(SessionMessage.photoSaved);
    } on GalleryException catch (error) {
      messages.show(switch (error.failure) {
        GalleryFailure.denied => SessionMessage.photoDenied,
        GalleryFailure.full => SessionMessage.photoFull,
        GalleryFailure.other => SessionMessage.photoFailed,
      });
    }
  }

  Future<void> _followTilt() async {
    final turns = await _ports.tilt.quarterTurns();
    if (!input.isTilting) return;
    unawaited(_tilt?.cancel());
    _tilt = _ports.tilt.readings.listen(
      (reading) => input.tiltReading(reading, turns),
      onError: (Object _) {
        input.cancelAll();
        messages.show(SessionMessage.tiltMissing);
      },
      cancelOnError: true,
    );
  }

  void _inputChanged() {
    if (!input.isTilting && _tilt != null) {
      unawaited(_tilt!.cancel());
      _tilt = null;
    }
    control.push();
    if (!_isLeaving) controls.notify();
  }

  void _stateChanged(LinkState state) {
    final phase = state.phase;
    input.enabled = phase == LinkPhase.ready;
    if (phase != LinkPhase.ready) audio.stop();
    if (_lastPhase == LinkPhase.ready &&
        phase != LinkPhase.ready &&
        phase != LinkPhase.disconnected) {
      if (settings.value.haptics) _ports.haptics.warning();
    }
    _lastPhase = phase;
    if (!state.isActive && _isPracticeRunning) {
      _isPracticeRunning = false;
      unawaited(_ports.practice.stop());
    }
    if (phase == LinkPhase.ready &&
        !isPractice &&
        !settings.value.hasConnected) {
      unawaited(settings.update(settings.value.copyWith(hasConnected: true)));
    }
    _ticker?.cancel();
    _ticker = state.isActive
        ? _ports.scheduler.every(_tickInterval, telemetry.notify)
        : null;
    _followCamera();
    notifyListeners();
  }

  /// The camera starts once TCP stands and never holds up driving.
  void _followCamera() {
    final endpoint = control.endpoint;
    final wanted =
        !_inBackground &&
        endpoint != null &&
        (link.showsCockpit || link.phase == LinkPhase.waitingForStatus);
    if (wanted && !camera.isOpen) {
      camera.open(endpoint.host, endpoint.cameraPort);
    } else if (!wanted && camera.isOpen) {
      camera.close();
    }
  }

  void _applySettings() => input.tuning = settings.value.tuning;

  @override
  void dispose() {
    settings.removeListener(_applySettings);
    unawaited(_tilt?.cancel());
    _ticker?.cancel();
    if (_isPracticeRunning) unawaited(_ports.practice.stop());
    sounds.dispose();
    audio.dispose();
    unawaited(control.dispose());
    unawaited(camera.dispose());
    messages.dispose();
    telemetry.dispose();
    controls.dispose();
    super.dispose();
  }
}

/// A signal without a value.
class Pulse extends ChangeNotifier {
  void notify() => notifyListeners();
}
