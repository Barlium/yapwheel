import 'package:flutter/widgets.dart';

import 'theme.dart';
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
          builder: (context, child) => Container(
            constraints: const BoxConstraints(minHeight: 50),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(
              color: widget.enabled ? AppColors.white : AppColors.quietTile,
              borderRadius: BorderRadius.circular(AppRadii.small),
              border: Border.all(
                color: widget.error != null
                    ? AppColors.error
                    : _focus.hasFocus
                    ? AppColors.ink
                    : AppColors.fieldBorder,
                width: 2,
              ),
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
        Semantics(
          liveRegion: true,
          child: Text(
            error,
            style: AppText.hint.copyWith(
              color: AppColors.error,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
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
    style: AppText.body.copyWith(fontSize: 18, fontFeatures: AppText.tabular),
    cursorColor: AppColors.ink,
    backgroundCursorColor: AppColors.line,
    selectionColor: AppColors.amber,
    onSubmitted: widget.onSubmitted,
  );
}
