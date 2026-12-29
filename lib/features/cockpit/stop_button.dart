import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../../session/robot_session.dart';
import '../../ui/app_text.dart';
import '../../ui/look.dart';
import '../../ui/surface.dart';
import '../../ui/tokens.dart';

/// SAFE-7. Works on touch down, not on release, and is never disabled.
class StopButton extends StatefulWidget {
  const StopButton({super.key, required this.session, required this.size});

  final RobotSession session;
  final Size size;

  @override
  State<StopButton> createState() => _StopButtonState();
}

class _StopButtonState extends State<StopButton> {
  bool _pressed = false;

  void _press(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
    final colors = AppLook.of(context).colors;
    return Semantics(
      container: true,
      button: true,
      label: AppLocalizations.of(context).stop,
      onTap: widget.session.stopAll,
      excludeSemantics: true,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) {
          widget.session.stopAll();
          _press(true);
        },
        onPointerUp: (_) => _press(false),
        onPointerCancel: (_) => _press(false),
        child: Pressed(
          isPressed: _pressed,
          child: Surface(
            kind: SurfaceKind.stop,
            width: widget.size.width,
            height: widget.size.height,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            color: colors.stop,
            radius: AppRadii.largeButton,
            border: _pressed
                ? BorderSide(color: colors.onStop, width: 3)
                : null,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: AppText(
                AppLocalizations.of(context).stop,
                TextRole.stop,
                align: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
