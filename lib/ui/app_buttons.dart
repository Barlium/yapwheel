import 'package:flutter/widgets.dart';

import 'tappable.dart';
import 'theme.dart';
import 'tokens.dart';

enum ButtonLook { main, outline }

/// Wide button. Grows with the text.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onTap,
    this.look = ButtonLook.main,
    this.icon,
    this.isSmall = false,
  });

  final String label;
  final VoidCallback? onTap;
  final ButtonLook look;
  final Widget? icon;
  final bool isSmall;

  @override
  Widget build(BuildContext context) {
    final radius = isSmall ? 13.0 : AppRadii.largeButton;
    final isMain = look == ButtonLook.main;
    return Tappable(
      label: label,
      onTap: onTap,
      borderRadius: radius,
      child: Opacity(
        opacity: onTap == null ? .45 : 1,
        child: Container(
          constraints: BoxConstraints(
            minHeight: isSmall ? AppSizes.touch : AppSizes.button,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isMain ? AppColors.amber : null,
            border: isMain ? null : Border.all(color: AppColors.ink, width: 2),
            borderRadius: BorderRadius.circular(radius),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon case final icon?) ...[icon, const SizedBox(width: 10)],
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: isSmall
                      ? AppText.button.copyWith(fontSize: 16)
                      : AppText.button,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Underlined text with a full-size touch target.
class AppLink extends StatelessWidget {
  const AppLink({
    super.key,
    required this.label,
    required this.onTap,
    this.isStrong = true,
  });

  final String label;
  final VoidCallback onTap;
  final bool isStrong;

  @override
  Widget build(BuildContext context) => Tappable(
    label: label,
    onTap: onTap,
    isLink: true,
    child: ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppSizes.touch,
        minWidth: AppSizes.touch,
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppText.body.copyWith(
            fontWeight: isStrong ? FontWeight.w700 : FontWeight.w600,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    ),
  );
}
