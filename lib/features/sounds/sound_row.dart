import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../data/sound_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../session/sound_library.dart';
import '../../ui/app_icons.dart';
import '../../ui/app_text.dart';
import '../../ui/look.dart';
import '../../ui/surface.dart';
import '../../ui/tappable.dart';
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
    final look = AppLook.of(context);
    final isPlaying = library.playingId == sound.id;
    final seconds = NumberFormat(
      '0.0',
      texts.localeName,
    ).format(sound.length.inMilliseconds / 1000);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: hasLine
            ? Border(
                top: BorderSide(color: look.colors.line, width: look.lineWidth),
              )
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
                AppText(sound.name, TextRole.soundName),
                AppText(
                  isPlaying
                      ? texts.soundRemaining(
                          seconds: (library.remaining.inMilliseconds / 1000)
                              .ceil(),
                        )
                      : texts.soundLength(length: seconds),
                  TextRole.hintNumber,
                ),
              ],
            ),
          ),
          Tappable(
            isFlat: true,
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
  Widget build(BuildContext context) {
    final colors = AppLook.of(context).colors;
    return Tappable(
      label: label,
      onTap: onTap,
      borderRadius: AppSizes.touch / 2,
      child: Opacity(
        opacity: onTap == null ? .4 : 1,
        child: Surface(
          kind: SurfaceKind.play,
          width: AppSizes.touch,
          height: AppSizes.touch,
          alignment: Alignment.center,
          isRound: true,
          color: isPlaying ? colors.amber : colors.playIdle,
          child: AppIcon(
            isPlaying ? AppIcons.pause : AppIcons.play,
            color: isPlaying ? colors.ink : colors.paper,
          ),
        ),
      ),
    );
  }
}
