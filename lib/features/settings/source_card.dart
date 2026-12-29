import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../core/ports/gateways.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_buttons.dart';
import '../../ui/app_card.dart';
import '../../ui/app_dialog.dart';
import '../../ui/app_icons.dart';
import '../../ui/app_text.dart';

/// N-13: opens the source code in the browser.
class SourceCard extends StatelessWidget {
  const SourceCard({
    super.key,
    required this.repository,
    required this.urls,
    required this.isOnRobotWifi,
  });

  final Uri repository;
  final UrlOpener urls;

  /// There is no internet there, so the page would stay empty.
  final bool isOnRobotWifi;

  Future<void> _open(BuildContext context) async {
    final texts = AppLocalizations.of(context);
    if (isOnRobotWifi) {
      final anyway = await showAppDialog(
        context,
        title: texts.sourceOfflineTitle,
        text: texts.sourceOfflineText,
        confirm: texts.openAnyway,
        canCancel: true,
      );
      if (!anyway) return;
    }
    if (await urls.open(repository) || !context.mounted) return;
    final copy = await showAppDialog(
      context,
      title: texts.linkFailedTitle,
      text: texts.linkFailedText(url: '$repository'),
      confirm: texts.copyAddress,
      canCancel: true,
    );
    if (copy) await Clipboard.setData(ClipboardData(text: '$repository'));
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Semantics(
            header: true,
            child: AppText(texts.openSource, TextRole.label),
          ),
          AppButton(
            label: texts.sourceCode,
            look: ButtonLook.outline,
            isSmall: true,
            icon: const AppIcon(AppIcons.code, size: 20),
            onTap: () => _open(context),
          ),
        ],
      ),
    );
  }
}
