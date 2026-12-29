import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../data/sound_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../session/sound_library.dart';
import '../../ui/app_icons.dart';
import '../../ui/tappable.dart';
import '../../ui/theme.dart';
import '../../ui/tokens.dart';
import 'sound_dialog.dart';

class SoundRow extends StatelessWidget {
  const SoundRow({
    super.key,
    required this.sound,
    required this.library,
    required this.canPlay,
    required this.hasLine,
  });

  final Sound sound;
  final SoundLibrary library;
  final bool canPlay;
  final bool hasLine;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final isPlaying = library.playingId == sound.id;
    final seconds = NumberFormat(
      '0.0',
      texts.localeName,
    ).format(sound.length.inMilliseconds / 1000);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: hasLine
            ? const Border(top: BorderSide(color: AppColors.line))
            : null,
      ),
      child: Row(
        children: [
          _PlayButton(
            label: isPlaying
                ? texts.soundStop(name: sound.name)
                : texts.soundPlay(name: sound.name),
            isPlaying: isPlaying,
            onTap: canPlay ? () => library.toggle(sound) : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(sound.name, style: AppText.rowTitle),
                Text(
                  isPlaying
                      ? texts.soundRemaining(
                          seconds: (library.remaining.inMilliseconds / 1000)
                              .ceil(),
                        )
                      : texts.soundLength(length: seconds),
                  style: AppText.hint.copyWith(fontFeatures: AppText.tabular),
                ),
              ],
            ),
          ),
          Tappable(
            label: texts.soundMore(name: sound.name),
            onTap: () => editSound(context, library, sound),
            child: const SizedBox.square(
              dimension: AppSizes.touch,
              child: Center(child: AppIcon(AppIcons.pencil, size: 22)),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({
    required this.label,
    required this.isPlaying,
    required this.onTap,
  });

  final String label;
  final bool isPlaying;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Tappable(
    label: label,
    onTap: onTap,
    borderRadius: AppSizes.touch / 2,
    child: Opacity(
      opacity: onTap == null ? .4 : 1,
      child: Container(
        width: AppSizes.touch,
        height: AppSizes.touch,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isPlaying ? AppColors.amber : AppColors.ink,
        ),
        child: AppIcon(
          isPlaying ? AppIcons.pause : AppIcons.play,
          color: isPlaying ? AppColors.ink : AppColors.paper,
        ),
      ),
    ),
  );
}
