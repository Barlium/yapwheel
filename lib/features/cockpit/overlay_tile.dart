import 'package:flutter/widgets.dart';

import '../../ui/app_icons.dart';
import '../../ui/look.dart';
import '../../ui/surface.dart';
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
    this.color,
  });

  final String label;
  final String icon;
  final VoidCallback? onTap;
  final double size;

  /// The colour above the picture when missing.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = AppLook.of(context).colors;
    return Tappable(
      label: label,
      onTap: onTap,
      child: Surface(
        kind: SurfaceKind.tile,
        width: size,
        height: size,
        alignment: Alignment.center,
        color: color ?? colors.tile,
        radius: AppRadii.button,
        child: AppIcon(
          icon,
          color: colors.paper.withValues(alpha: onTap == null ? .4 : 1),
        ),
      ),
    );
  }
}

/// Dark bar behind labels above the picture.
class OverlayBar extends StatelessWidget {
  const OverlayBar({super.key, required this.child, this.padding = 14});

  final Widget child;
  final double padding;

  @override
  Widget build(BuildContext context) => Surface(
    kind: SurfaceKind.bar,
    height: AppSizes.touch,
    padding: EdgeInsets.symmetric(horizontal: padding),
    color: AppLook.of(context).colors.bar,
    radius: 12,
    child: FittedBox(fit: BoxFit.scaleDown, child: child),
  );
}
