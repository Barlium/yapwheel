import 'package:flutter/widgets.dart';

import '../../data/sound_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../session/sound_library.dart';
import '../../ui/app_buttons.dart';
import '../../ui/app_dialog.dart';
import '../../ui/app_text_field.dart';

enum _Choice { delete }

/// Rename or delete.
Future<void> editSound(
  BuildContext context,
  SoundLibrary library,
  Sound sound,
) async {
  final result = await showAppPanel<Object>(
    context,
    (context) => _SoundEditor(sound),
  );
  if (result is String) return library.rename(sound, result);
  if (result != _Choice.delete || !context.mounted) return;
  final texts = AppLocalizations.of(context);
  final confirmed = await showAppDialog(
    context,
    title: texts.deleteTitle(name: sound.name),
    text: texts.deleteText,
    confirm: texts.delete,
    canCancel: true,
  );
  if (confirmed) await library.delete(sound);
}

/// Closes with the new name or [_Choice.delete].
class _SoundEditor extends StatefulWidget {
  const _SoundEditor(this.sound);

  final Sound sound;

  @override
  State<_SoundEditor> createState() => _SoundEditorState();
}

class _SoundEditorState extends State<_SoundEditor> {
  late final _name = TextEditingController(text: widget.sound.name);
  bool _isEmpty = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) return setState(() => _isEmpty = true);
    Navigator.of(context).pop<Object>(name);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return AppDialogFrame(
      title: texts.rename,
      actions: [
        AppButton(label: texts.save, onTap: _save),
        AppButton(
          label: texts.delete,
          look: ButtonLook.outline,
          onTap: () => Navigator.of(context).pop<Object>(_Choice.delete),
        ),
      ],
      child: AppTextField(
        label: texts.soundName,
        controller: _name,
        error: _isEmpty ? texts.nameEmpty : null,
        onSubmitted: (_) => _save(),
      ),
    );
  }
}
