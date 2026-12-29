import 'package:flutter/widgets.dart';

import '../../ui/app_icons.dart';
import '../../ui/tappable.dart';
import '../../ui/tokens.dart';

/// Square icon button above the picture.
class OverlayTile extends StatelessWidget {
  const OverlayTile({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.size = AppSizes.touch,
    this.color = AppColors.overlay,
  });

  final String label;
  final String icon;
  final VoidCallback? onTap;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Tappable(
    label: label,
    onTap: onTap,
    child: Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadii.button),
      ),
      child: AppIcon(
        icon,
        color: AppColors.paper.withValues(alpha: onTap == null ? .4 : 1),
      ),
    ),
  );
}

/// Dark bar behind labels above the picture.
class OverlayBar extends StatelessWidget {
  const OverlayBar({super.key, required this.child, this.padding = 14});

  final Widget child;
  final double padding;

  @override
  Widget build(BuildContext context) => Container(
    height: AppSizes.touch,
    padding: EdgeInsets.symmetric(horizontal: padding),
    decoration: BoxDecoration(
      color: AppColors.overlay,
      borderRadius: BorderRadius.circular(12),
    ),
    child: FittedBox(fit: BoxFit.scaleDown, child: child),
  );
}
