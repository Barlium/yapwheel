import 'package:flutter/widgets.dart';

import 'app_icons.dart';
import 'tappable.dart';
import 'theme.dart';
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
                Text(label, style: AppText.label),
                if (hint case final hint?)
                  Text(hint, style: AppText.hint.copyWith(height: 1.35)),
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
  Widget build(BuildContext context) => AnimatedContainer(
    duration: AppMotion.of(context, AppMotion.normal),
    curve: AppMotion.curve,
    width: 52,
    height: 32,
    padding: const EdgeInsets.all(4),
    alignment: value ? Alignment.centerRight : Alignment.centerLeft,
    decoration: BoxDecoration(
      color: value ? AppColors.ink : AppColors.switchOff,
      borderRadius: BorderRadius.circular(16),
    ),
    child: const SizedBox.square(
      dimension: 24,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
        ),
      ),
    ),
  );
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
    label: value == null ? label : '$label, $value',
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        spacing: 8,
        children: [
          Expanded(flex: 3, child: Text(label, style: AppText.label)),
          if (value case final value?)
            Expanded(
              flex: 2,
              child: Text(value, textAlign: TextAlign.end, style: AppText.hint),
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

  static const _stackFromScale = 1.4;

  final List<T> values;
  final T selected;
  final String Function(T value) nameOf;
  final ValueChanged<T> onPick;

  @override
  Widget build(BuildContext context) {
    final stacked =
        MediaQuery.textScalerOf(context).scale(1) >= _stackFromScale;
    final buttons = [for (final value in values) _button(value)];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.ground,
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

  Widget _button(T value) {
    final isSelected = value == selected;
    return Tappable(
      label: nameOf(value),
      selected: isSelected,
      borderRadius: AppRadii.small,
      onTap: () => onPick(value),
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSizes.touch),
        padding: const EdgeInsets.all(8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.ink : null,
          borderRadius: BorderRadius.circular(AppRadii.small),
        ),
        child: Text(
          nameOf(value),
          textAlign: TextAlign.center,
          style: AppText.body.copyWith(
            fontWeight: FontWeight.w700,
            color: isSelected ? AppColors.paper : AppColors.ink,
          ),
        ),
      ),
    );
  }
}
