import 'package:flutter/widgets.dart';

import 'app_text.dart';
import 'look.dart';
import 'surface.dart';
import 'tappable.dart';
import 'tokens.dart';

enum ButtonLook { main, outline, dark }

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
    final colors = AppLook.of(context).colors;
    return Tappable(
      label: label,
      onTap: onTap,
      borderRadius: radius,
      child: Opacity(
        opacity: onTap == null ? .45 : 1,
        child: Surface(
          kind: look == ButtonLook.outline
              ? SurfaceKind.outline
              : SurfaceKind.button,
          constraints: BoxConstraints(
            minHeight: isSmall ? AppSizes.touch : AppSizes.button,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          color: switch (look) {
            ButtonLook.main => colors.amber,
            ButtonLook.outline => colors.outlineFill,
            ButtonLook.dark => colors.darkButton,
          },
          border: look == ButtonLook.outline
              ? BorderSide(color: colors.ink, width: 2)
              : null,
          radius: radius,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon case final icon?) ...[icon, const SizedBox(width: 10)],
              Flexible(
                child: AppText(
                  label,
                  isSmall ? TextRole.smallButton : TextRole.button,
                  align: TextAlign.center,
                  color: look == ButtonLook.dark ? colors.onDarkButton : null,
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
    isFlat: true,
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
        child: AppText(
          label,
          isStrong ? TextRole.link : TextRole.quietLink,
          align: TextAlign.center,
        ),
      ),
    ),
  );
}
