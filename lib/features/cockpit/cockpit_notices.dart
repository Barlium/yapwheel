import 'package:flutter/widgets.dart';

import '../../core/audio/audio_controller.dart';
import '../../core/control/link_state.dart';
import '../../l10n/app_localizations.dart';
import '../../session/message_board.dart';
import '../../session/robot_session.dart';
import '../../ui/app_text.dart';
import '../../ui/look.dart';
import '../../ui/surface.dart';
import '../../ui/tappable.dart';
import '../../ui/tokens.dart';

/// One line above the controls: messages first, then the camera (F-12).
class CockpitNotice extends StatelessWidget {
  const CockpitNotice({super.key, required this.session});

  final RobotSession session;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      session.messages,
      session.telemetry,
      session.audio,
    ]),
    builder: (context, _) {
      final (text, warning) = _current(AppLocalizations.of(context));
      if (text == null) return const SizedBox.shrink();
      final colors = AppLook.of(context).colors;
      return Semantics(
        liveRegion: true,
        child: Surface(
          kind: SurfaceKind.notice,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          color: warning ? colors.amber : colors.plate,
          radius: 10,
          child: AppText(
            text,
            TextRole.message,
            align: TextAlign.center,
            maxLines: 3,
            scaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.6),
          ),
        ),
      );
    },
  );

  (String?, bool) _current(AppLocalizations texts) {
    if (session.messages.value case final message?) {
      return (messageText(message, texts), message.isProblem);
    }
    if (session.link.phase != LinkPhase.ready) return (null, false);
    final audio = session.audio;
    if (audio.isTalking) return (texts.talkNotice, false);
    if (session.camera.frozenFor case final frozen?) {
      return (texts.cameraFrozen(seconds: frozen.inSeconds), true);
    }
    if (session.camera.isMissing) return (texts.cameraWaiting, true);
    if (audio.controller.activity == AudioActivity.playing) {
      return (texts.soundNotice(name: audio.soundName ?? ''), false);
    }
    return (null, false);
  }
}

String messageText(SessionMessage message, AppLocalizations texts) =>
    switch (message) {
      SessionMessage.tiltMissing => texts.tiltMissing,
      SessionMessage.photoSaved => texts.photoSaved,
      SessionMessage.photoDenied => texts.photoDenied,
      SessionMessage.photoFull => texts.photoFull,
      SessionMessage.photoFailed => texts.photoFailed,
      SessionMessage.micDenied => texts.micDenied,
      SessionMessage.micBlocked => texts.micBlocked,
      SessionMessage.micBusy => texts.micBusy,
      SessionMessage.micLost => texts.micLost,
      SessionMessage.audioSendFailed => texts.audioSendFailed,
    };

/// Shown while the robot is silent. Never covers the stop button.
class SignalLostCard extends StatelessWidget {
  const SignalLostCard({super.key, required this.session});

  final RobotSession session;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final colors = AppLook.of(context).colors;
    final reconnecting = session.link.phase != LinkPhase.locked;
    return Surface(
      kind: SurfaceKind.dialog,
      constraints: const BoxConstraints(maxWidth: 340),
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      color: colors.plate,
      radius: AppRadii.largeButton,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              liveRegion: true,
              child: AppText(texts.lostTitle, TextRole.noticeTitle),
            ),
            const SizedBox(height: 8),
            AppText(
              reconnecting ? texts.reconnecting : texts.lostText,
              TextRole.bodySmall,
            ),
            const SizedBox(height: 16),
            Tappable(
              label: texts.disconnect,
              onTap: session.disconnect,
              borderRadius: 12,
              child: Surface(
                kind: SurfaceKind.button,
                constraints: const BoxConstraints(minHeight: AppSizes.touch),
                alignment: Alignment.center,
                padding: const EdgeInsets.all(8),
                color: colors.darkButton,
                radius: 12,
                child: AppText(
                  texts.disconnect,
                  TextRole.overlayButton,
                  align: TextAlign.center,
                  color: colors.onDarkButton,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
