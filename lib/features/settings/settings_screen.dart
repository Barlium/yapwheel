import 'package:flutter/widgets.dart';

import '../../core/ports/gateways.dart';
import '../../data/app_settings.dart';
import '../../l10n/app_localizations.dart';
import '../../session/robot_session.dart';
import '../../ui/app_card.dart';
import '../../ui/app_page.dart';
import '../../ui/app_rows.dart';
import '../../ui/app_text.dart';
import 'address_card.dart';
import 'language_screen.dart';
import 'look_card.dart';
import 'source_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.session,
    required this.urls,
    required this.repository,
    required this.onOpen,
    required this.onPractice,
    required this.onOpenDiagnostics,
    required this.onOpenLegal,
  });

  final RobotSession session;
  final UrlOpener urls;

  /// Null hides the card about the source code.
  final Uri? repository;

  /// Opens a page of this feature.
  final void Function(Widget page) onOpen;
  final VoidCallback onPractice;
  final VoidCallback onOpenDiagnostics;
  final VoidCallback onOpenLegal;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final settings = session.settings;
    return ListenableBuilder(
      listenable: Listenable.merge([session, settings]),
      builder: (context, _) {
        final values = settings.value;
        return AppPage(
          title: texts.settings,
          children: [
            LookCard(settings: settings),
            AddressCard(settings: settings, isLocked: session.link.isActive),
            AppCard.rows(
              rows: [
                SwitchRow(
                  label: texts.autoConnect,
                  hint: texts.autoConnectHint,
                  value: values.autoConnect,
                  onChanged: (on) =>
                      settings.update(values.copyWith(autoConnect: on)),
                ),
                SwitchRow(
                  label: texts.fillScreen,
                  hint: texts.fillScreenHint,
                  value: values.fillScreen,
                  onChanged: (on) =>
                      settings.update(values.copyWith(fillScreen: on)),
                ),
              ],
            ),
            _links(texts, values),
            if (repository case final repository?)
              SourceCard(
                repository: repository,
                urls: urls,
                isOnRobotWifi: session.link.isActive && !session.isPractice,
              ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: AppText(
                texts.unofficial,
                TextRole.hint,
                align: TextAlign.center,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _links(AppLocalizations texts, AppSettings values) => AppCard.rows(
    rows: [
      LinkRow(
        label: texts.language,
        value: languageName(values.language, texts),
        onTap: () => onOpen(LanguageScreen(settings: session.settings)),
      ),
      LinkRow(
        label: texts.practiceMode,
        value: texts.practiceHint,
        onTap: onPractice,
      ),
      LinkRow(label: texts.diagnostics, onTap: onOpenDiagnostics),
      LinkRow(label: texts.legal, onTap: onOpenLegal),
    ],
  );
}
