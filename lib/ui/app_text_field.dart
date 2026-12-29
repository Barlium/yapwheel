import 'package:flutter/widgets.dart';

import 'app_text.dart';
import 'look.dart';
import 'palette.dart';
import 'surface.dart';
import 'tokens.dart';

/// One line of text with its label for screen readers and an error below.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.error,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
    this.keyboardType = TextInputType.text,
  });

  final String label;
  final TextEditingController controller;
  final String? error;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;
  final bool autofocus;
  final TextInputType keyboardType;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField>
    implements TextSelectionGestureDetectorBuilderDelegate {
  final _focus = FocusNode();
  late final _gestures = TextSelectionGestureDetectorBuilder(delegate: this);

  AppPalette get _colors => AppLook.of(context).colors;

  @override
  final editableTextKey = GlobalKey<EditableTextState>();

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => widget.enabled;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 6,
    children: [
      Semantics(
        label: widget.label,
        textField: true,
        enabled: widget.enabled,
        child: ListenableBuilder(
          listenable: _focus,
          builder: (context, child) => Surface(
            kind: SurfaceKind.field,
            constraints: const BoxConstraints(minHeight: 50),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            alignment: Alignment.centerLeft,
            color: widget.enabled ? _colors.field : _colors.onPlate,
            radius: AppRadii.small,
            border: BorderSide(
              color: widget.error != null
                  ? _colors.error
                  : _focus.hasFocus
                  ? _colors.fieldFocus
                  : _colors.fieldBorder,
              width: 2,
            ),
            child: child,
          ),
          child: _gestures.buildGestureDetector(
            behavior: HitTestBehavior.translucent,
            child: _editable(),
          ),
        ),
      ),
      if (widget.error case final error?)
        Semantics(liveRegion: true, child: AppText(error, TextRole.error)),
    ],
  );

  Widget _editable() => EditableText(
    key: editableTextKey,
    controller: widget.controller,
    focusNode: _focus,
    readOnly: !widget.enabled,
    autofocus: widget.autofocus,
    keyboardType: widget.keyboardType,
    autocorrect: false,
    enableSuggestions: false,
    rendererIgnoresPointer: true,
    style: AppText.styleOf(context, TextRole.field),
    cursorColor: _colors.ink,
    backgroundCursorColor: _colors.line,
    selectionColor: _colors.amber,
    onSubmitted: widget.onSubmitted,
  );
}
