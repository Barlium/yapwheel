import 'package:flutter/widgets.dart';

import '../../core/audio/import_run.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_buttons.dart';
import '../../ui/app_card.dart';
import '../../ui/app_text.dart';
import '../../ui/progress_bar.dart';

/// Shows how far an import is and lets the user stop it.
class ImportCard extends StatelessWidget {
  const ImportCard({super.key, required this.run, required this.onCancel});

  final ImportRun run;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final percent = texts.percentValue(percent: run.percent);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Semantics(
            liveRegion: true,
            child: AppText(
              texts.importRunning(name: run.name),
              TextRole.soundName,
            ),
          ),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: ProgressBar(
                  label: texts.importProgress,
                  value: percent,
                  share: run.percent / 100,
                ),
              ),
              ExcludeSemantics(child: AppText(percent, TextRole.strongNumber)),
            ],
          ),
          AppButton(
            label: texts.cancel,
            look: ButtonLook.outline,
            isSmall: true,
            onTap: onCancel,
          ),
        ],
      ),
    );
  }
}
