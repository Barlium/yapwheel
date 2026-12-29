import 'package:flutter/widgets.dart';

import '../../core/input/drive_input.dart';
import '../../l10n/app_localizations.dart';
import '../../session/robot_session.dart';
import '../../ui/app_icons.dart';
import '../../ui/look.dart';
import '../../ui/surface.dart';
import '../../ui/tokens.dart';

/// F-05. Four buttons, several fingers at once are fine.
class ArrowPad extends StatelessWidget {
  const ArrowPad({
    super.key,
    required this.session,
    required this.size,
    this.color,
  });

  final RobotSession session;
  final double size;

  /// The colour above the picture when missing.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final colors = AppLook.of(context).colors;
    Widget arrow(
      Alignment alignment,
      DriveDirection direction,
      String label,
      String icon,
      int quarterTurns,
    ) => Align(
      alignment: alignment,
      child: _Arrow(
        session: session,
        direction: direction,
        label: label,
        icon: icon,
        quarterTurns: quarterTurns,
        color: color ?? colors.panel,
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
              0,
            ),
            arrow(
              Alignment.centerLeft,
              DriveDirection.left,
              texts.left,
              AppIcons.left,
              1,
            ),
            arrow(
              Alignment.centerRight,
              DriveDirection.right,
              texts.right,
              AppIcons.right,
              3,
            ),
            arrow(
              Alignment.bottomCenter,
              DriveDirection.backward,
              texts.backward,
              AppIcons.down,
              2,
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
    required this.quarterTurns,
    required this.color,
    required this.size,
  });

  final RobotSession session;
  final DriveDirection direction;
  final String label;
  final String icon;
  final int quarterTurns;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final look = AppLook.of(context);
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
        child: Pressed(
          isPressed: held,
          child: Surface(
            kind: SurfaceKind.pad,
            width: size,
            height: size,
            alignment: Alignment.center,
            color: held ? look.colors.panelActive : color,
            radius: 13,
            border: BorderSide(color: look.colors.panelBorder, width: 2),
            child: look.driveArrow(icon, quarterTurns),
          ),
        ),
      ),
    );
  }
}
