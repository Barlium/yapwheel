import 'package:flutter/widgets.dart';

import '../../core/audio/audio_controller.dart';
import '../../core/control/link_state.dart';
import '../../l10n/app_localizations.dart';
import '../../session/message_board.dart';
import '../../session/robot_session.dart';
import '../../ui/tappable.dart';
import '../../ui/theme.dart';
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
      return Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: warning ? AppColors.amber : AppColors.paper,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            maxLines: 3,
            style: AppText.overlay.copyWith(color: AppColors.ink),
            textScaler: MediaQuery.textScalerOf(context)
                .clamp(maxScaleFactor: 1.6),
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
    final reconnecting = session.link.phase != LinkPhase.locked;
    return Container(
      constraints: const BoxConstraints(maxWidth: 340),
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(AppRadii.largeButton),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                texts.lostTitle,
                style: AppText.title.copyWith(fontSize: 27, height: 1.1),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              reconnecting ? texts.reconnecting : texts.lostText,
              style: AppText.body.copyWith(fontSize: 15),
            ),
            const SizedBox(height: 16),
            Tappable(
              label: texts.disconnect,
              onTap: session.disconnect,
              borderRadius: 12,
              child: Container(
                constraints: const BoxConstraints(minHeight: AppSizes.touch),
                alignment: Alignment.center,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.ink,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  texts.disconnect,
                  textAlign: TextAlign.center,
                  style: AppText.overlay.copyWith(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
