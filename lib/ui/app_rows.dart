import 'package:flutter/widgets.dart';

import 'app_icons.dart';
import 'app_text.dart';
import 'look.dart';
import 'palette.dart';
import 'surface.dart';
import 'tappable.dart';
import 'tokens.dart';

/// On or off, with an optional explanation. The whole row can be tapped.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.hint,
  });

  final String label;
  final String? hint;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Tappable(
    isFlat: true,
    label: hint == null ? label : '$label. $hint',
    toggled: value,
    onTap: () => onChanged(!value),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppText(label, TextRole.label),
                if (hint case final hint?) AppText(hint, TextRole.rowHint),
              ],
            ),
          ),
          _Switch(value: value),
        ],
      ),
    ),
  );
}

class _Switch extends StatelessWidget {
  const _Switch({required this.value});

  final bool value;

  @override
  Widget build(BuildContext context) {
    final look = AppLook.of(context);
    return Surface(
      kind: SurfaceKind.toggle,
      duration: AppMotion.of(context, AppMotion.normal),
      width: 52,
      height: 32,
      padding: const EdgeInsets.all(4),
      alignment: value ? Alignment.centerRight : Alignment.centerLeft,
      color: value ? look.colors.switchOn : look.colors.switchOff,
      radius: 16,
      child: SizedBox.square(
        dimension: 24,
        child: DecoratedBox(decoration: look.switchKnob),
      ),
    );
  }
}

/// Leads to another page.
class LinkRow extends StatelessWidget {
  const LinkRow({
    super.key,
    required this.label,
    required this.onTap,
    this.value,
  });

  final String label;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tappable(
    isFlat: true,
    label: value == null ? label : '$label, $value',
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        spacing: 8,
        children: [
          if (value != null && hasLargeText(context))
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(label, TextRole.label),
                  AppText(value!, TextRole.hint),
                ],
              ),
            )
          else
            Expanded(flex: 3, child: AppText(label, TextRole.label)),
          if (value case final value? when !hasLargeText(context))
            Expanded(
              flex: 2,
              child: AppText(value, TextRole.hint, align: TextAlign.end),
            ),
          const AppIcon(AppIcons.forward, size: 20),
        ],
      ),
    ),
  );
}

/// Picks one of a few. Stacks when the texts get too wide.
class ChoiceBar<T> extends StatelessWidget {
  const ChoiceBar({
    super.key,
    required this.values,
    required this.selected,
    required this.nameOf,
    required this.onPick,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) nameOf;
  final ValueChanged<T> onPick;

  @override
  Widget build(BuildContext context) {
    final stacked = hasLargeText(context);
    final colors = AppLook.of(context).colors;
    final buttons = [for (final value in values) _button(value, colors)];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.ground,
        borderRadius: BorderRadius.circular(AppRadii.button),
      ),
      child: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: buttons,
            )
          : Row(
              spacing: 4,
              children: [for (final button in buttons) Expanded(child: button)],
            ),
    );
  }

  Widget _button(T value, AppPalette colors) {
    final isSelected = value == selected;
    return Tappable(
      isFlat: true,
      label: nameOf(value),
      selected: isSelected,
      borderRadius: AppRadii.small,
      onTap: () => onPick(value),
      child: Surface(
        kind: SurfaceKind.segment,
        constraints: const BoxConstraints(minHeight: AppSizes.touch),
        padding: const EdgeInsets.all(8),
        alignment: Alignment.center,
        color: isSelected ? colors.choiceOn : const Color(0x00000000),
        radius: AppRadii.small,
        child: AppText(
          nameOf(value),
          TextRole.strong,
          align: TextAlign.center,
          color: isSelected ? colors.onChoice : colors.ink,
        ),
      ),
    );
  }
}
