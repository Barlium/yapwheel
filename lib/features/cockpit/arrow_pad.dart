import 'package:flutter/widgets.dart';

import '../../core/input/drive_input.dart';
import '../../l10n/app_localizations.dart';
import '../../session/robot_session.dart';
import '../../ui/app_icons.dart';
import '../../ui/tokens.dart';

/// F-05. Four buttons, several fingers at once are fine.
class ArrowPad extends StatelessWidget {
  const ArrowPad({
    super.key,
    required this.session,
    required this.size,
    this.color = AppColors.panel,
  });

  final RobotSession session;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    Widget arrow(
      Alignment alignment,
      DriveDirection direction,
      String label,
      String icon,
    ) => Align(
      alignment: alignment,
      child: _Arrow(
        session: session,
        direction: direction,
        label: label,
        icon: icon,
        color: color,
        size: (size * .32).clamp(AppSizes.touch, double.infinity),
      ),
    );
    return SizedBox.square(
      dimension: size,
      child: ListenableBuilder(
        listenable: session.controls,
        builder: (context, _) => Stack(
          children: [
            arrow(
              Alignment.topCenter,
              DriveDirection.forward,
              texts.forward,
              AppIcons.up,
            ),
            arrow(
              Alignment.centerLeft,
              DriveDirection.left,
              texts.left,
              AppIcons.left,
            ),
            arrow(
              Alignment.centerRight,
              DriveDirection.right,
              texts.right,
              AppIcons.right,
            ),
            arrow(
              Alignment.bottomCenter,
              DriveDirection.backward,
              texts.backward,
              AppIcons.down,
            ),
          ],
        ),
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({
    required this.session,
    required this.direction,
    required this.label,
    required this.icon,
    required this.color,
    required this.size,
  });

  final RobotSession session;
  final DriveDirection direction;
  final String label;
  final String icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final held = session.input.heldDirections.contains(direction);
    return Semantics(
      container: true,
      button: true,
      label: label,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (event) => session.touched(
          accepted: session.input.arrowDown(event.pointer, direction),
        ),
        onPointerUp: (event) => session.input.release(event.pointer),
        onPointerCancel: (event) => session.input.release(event.pointer),
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: held ? AppColors.panelActive : color,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppColors.panelBorder, width: 2),
          ),
          child: AppIcon(icon, color: AppColors.paper, strokeWidth: 2.8),
        ),
      ),
    );
  }
}
