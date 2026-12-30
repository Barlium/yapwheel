import 'package:flutter/widgets.dart';

import '../../core/control/link_state.dart';
import '../../l10n/app_localizations.dart';
import '../../session/robot_session.dart';
import '../../session/sound_library.dart';
import '../../ui/app_buttons.dart';
import '../../ui/app_card.dart';
import '../../ui/app_icons.dart';
import '../../ui/app_page.dart';
import '../../ui/app_text.dart';
import '../../ui/microphone_question.dart';
import '../../ui/slider_row.dart';
import 'import_card.dart';
import 'sound_row.dart';

/// N-05: the user's own sounds.
class SoundsScreen extends StatelessWidget {
  const SoundsScreen({super.key, required this.session});

  final RobotSession session;

  Future<void> _record(BuildContext context) async {
    final texts = AppLocalizations.of(context);
    final allowed = await askForMicrophone(
      context,
      session.audio.permissions,
      reason: texts.micReasonRecord,
    );
    if (!allowed) return;
    final library = session.sounds;
    library.startRecording(
      texts.recordingName(count: library.sounds.length + 1),
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
    onPopInvokedWithResult: (_, _) => session.sounds.recorder.stop(),
    child: ListenableBuilder(
      listenable: Listenable.merge([
        session,
        session.sounds,
        // Counts the remaining seconds down.
        session.telemetry,
      ]),
      builder: (context, _) => _page(context),
    ),
  );

  Widget _page(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final library = session.sounds;
    final recorder = library.recorder;
    final sounds = library.sounds;
    final canPlay = session.link.phase == LinkPhase.ready;
    return AppPage(
      title: texts.sounds,
      actions: [
        AppButton(
          label: texts.importFile,
          look: ButtonLook.outline,
          icon: const AppIcon(AppIcons.plus, size: 22),
          onTap: recorder.isRecording || library.isImporting
              ? null
              : library.importFile,
        ),
        AppButton(
          label: recorder.isRecording ? texts.recordStop : texts.recordNew,
          onTap: recorder.isRecording
              ? recorder.stop
              : library.isImporting
              ? null
              : () => _record(context),
        ),
      ],
      children: [
        _Hint(texts.soundsIntro),
        if (library.problem case final problem?)
          _Notice(_problemText(problem, texts)),
        if (library.running case final run?)
          ImportCard(run: run, onCancel: library.cancelImport),
        if (recorder.isRecording)
          _Notice(texts.recording(seconds: recorder.length.inSeconds)),
        if (sounds.isEmpty)
          AppCard(child: Text(texts.soundsEmpty))
        else ...[
          if (!canPlay) _Hint(texts.soundNeedsRobot),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              children: [
                for (final sound in sounds)
                  SoundRow(
                    key: ValueKey(sound.id),
                    sound: sound,
                    library: library,
                    canPlay: canPlay && !recorder.isRecording,
                    hasLine: sound != sounds.first,
                  ),
              ],
            ),
          ),
        ],
        AppCard(child: _volume(texts)),
      ],
    );
  }

  Widget _volume(AppLocalizations texts) => ValueListenableBuilder(
    valueListenable: session.settings,
    builder: (context, settings, _) => SliderRow(
      label: texts.volume,
      value: settings.clipLevel,
      min: 10,
      max: 100,
      step: 10,
      format: (percent) => texts.percentValue(percent: percent),
      onChanged: (value) =>
          session.settings.update(settings.copyWith(clipLevel: value)),
    ),
  );

  String _problemText(SoundProblem problem, AppLocalizations texts) =>
      switch (problem) {
        SoundProblem.unsupported => texts.wavUnsupported,
        SoundProblem.broken => texts.wavBroken,
        SoundProblem.empty => texts.wavEmpty,
        SoundProblem.tooLong => texts.wavTooLong,
        SoundProblem.tooBig => texts.wavTooBig,
        SoundProblem.unreadable => texts.importFailed,
        SoundProblem.storageFull => texts.storageFull,
        SoundProblem.recordingTooShort => texts.recordTooShort,
        SoundProblem.micDenied => texts.micBlocked,
        SoundProblem.micBusy => texts.micBusy,
      };
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: AppText(text, TextRole.hint),
  );
}

class _Notice extends StatelessWidget {
  const _Notice(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: AppCard.notice(child: AppText(text, TextRole.notice)),
  );
}
