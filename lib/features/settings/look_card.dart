import 'package:flutter/widgets.dart';

import '../../data/app_settings.dart';
import '../../data/settings_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_card.dart';
import '../../ui/app_icons.dart';
import '../../ui/app_text.dart';
import '../../ui/look.dart';
import '../../ui/surface.dart';
import '../../ui/tappable.dart';
import '../../ui/tokens.dart';
import 'look_preview.dart';

/// Chooses the appearance of the app with a small picture of each.
class LookCard extends StatelessWidget {
  const LookCard({super.key, required this.settings});

  final SettingsRepository settings;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final tiles = [
      _tile(context, LookChoice.clear, texts.lookClear),
      _tile(context, LookChoice.comic, texts.lookComic),
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          AppText(texts.look, TextRole.label),
          if (MediaQuery.textScalerOf(context).scale(1) >= 1.4)
            ...tiles
          else
            Row(
              spacing: 12,
              children: [for (final tile in tiles) Expanded(child: tile)],
            ),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, LookChoice choice, String name) {
    final colors = AppLook.of(context).colors;
    final isChosen = settings.value.look == choice;
    return Tappable(
      label: name,
      selected: isChosen,
      onTap: () => settings.update(settings.value.copyWith(look: choice)),
      child: Surface(
        kind: SurfaceKind.plate,
        color: isChosen ? colors.amber : colors.field,
        radius: AppRadii.button,
        border: BorderSide(
          color: isChosen ? colors.ink : colors.fieldBorder,
          width: 2,
        ),
        padding: const EdgeInsets.fromLTRB(7, 7, 7, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 220),
              child: LookPreview(choice),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 6,
              children: [
                if (isChosen)
                  AppIcon(
                    AppIcons.check,
                    size: 18,
                    strokeWidth: 3.4,
                    color: colors.ink,
                  ),
                Flexible(child: AppText(name, TextRole.strong)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
