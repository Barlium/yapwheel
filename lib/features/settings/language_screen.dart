import 'package:flutter/widgets.dart';

import '../../data/app_settings.dart';
import '../../data/settings_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_card.dart';
import '../../ui/app_icons.dart';
import '../../ui/app_page.dart';
import '../../ui/app_text.dart';
import '../../ui/tappable.dart';

String languageName(LanguageChoice choice, AppLocalizations texts) =>
    switch (choice) {
      LanguageChoice.system => texts.languageSystem,
      LanguageChoice.de => texts.languageGerman,
      LanguageChoice.en => texts.languageEnglish,
    };

/// N-12
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key, required this.settings});

  final SettingsRepository settings;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return AppPage(
      title: texts.language,
      children: [
        ValueListenableBuilder(
          valueListenable: settings,
          builder: (context, values, _) => AppCard.rows(
            rows: [
              for (final choice in LanguageChoice.values)
                _row(
                  languageName(choice, texts),
                  isSelected: choice == values.language,
                  onTap: () =>
                      settings.update(values.copyWith(language: choice)),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(
    String name, {
    required bool isSelected,
    required VoidCallback onTap,
  }) => Tappable(
    isFlat: true,
    label: name,
    selected: isSelected,
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        children: [
          Expanded(child: AppText(name, TextRole.label)),
          if (isSelected) const AppIcon(AppIcons.check, size: 22),
        ],
      ),
    ),
  );
}
