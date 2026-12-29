import 'package:flutter/widgets.dart';

import '../../core/control/link_state.dart';
import '../../l10n/app_localizations.dart';
import '../../session/robot_session.dart';
import '../../ui/app_buttons.dart';
import '../../ui/app_card.dart';
import '../../ui/app_page.dart';
import '../../ui/app_text.dart';
import 'progress_step.dart';

/// The real progress of a connection, step by step.
class ConnectingScreen extends StatelessWidget {
  const ConnectingScreen({super.key, required this.session});

  final RobotSession session;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final link = session.link;
    final isOpen = link.phase == LinkPhase.waitingForStatus;
    return AppPage(
      title: texts.connectingTitle,
      onBack: session.disconnect,
      actions: [
        AppButton(
          label: texts.cancel,
          look: ButtonLook.outline,
          onTap: session.disconnect,
        ),
      ],
      children: [
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ProgressStep(
                title: texts.stepControl,
                hint: isOpen ? texts.stepControlDone : texts.stepControlBusy,
                progress: isOpen ? StepProgress.done : StepProgress.busy,
              ),
              ProgressStep(
                title: texts.stepStatus,
                hint: isOpen ? texts.stepStatusBusy : texts.stepStatusIdle,
                progress: isOpen ? StepProgress.busy : StepProgress.idle,
              ),
              ValueListenableBuilder(
                valueListenable: session.camera.image,
                builder: (context, image, _) {
                  final (hint, progress) = switch ((isOpen, image != null)) {
                    (false, _) => (texts.stepCameraIdle, StepProgress.idle),
                    (_, false) => (texts.stepCameraBusy, StepProgress.busy),
                    _ => (texts.stepCameraDone, StepProgress.done),
                  };
                  return ProgressStep(
                    title: texts.stepCamera,
                    hint: hint,
                    progress: progress,
                  );
                },
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Semantics(
            liveRegion: true,
            child: AppText(
              link.isSlow ? texts.connectingSlow : texts.connectingHint,
              link.isSlow ? TextRole.body : TextRole.hint,
            ),
          ),
        ),
      ],
    );
  }
}
