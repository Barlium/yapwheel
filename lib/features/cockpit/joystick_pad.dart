import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../../session/robot_session.dart';
import '../../ui/look.dart';
import '../../ui/tokens.dart';

/// N-01. The knob follows the finger directly and springs back when released.
class JoystickPad extends StatelessWidget {
  const JoystickPad({
    super.key,
    required this.session,
    required this.size,
    this.color,
  });

  final RobotSession session;
  final double size;

  /// The colour above the picture when missing.
  final Color? color;

  /// Shares of the pad size, from the design.
  static const _travel = 46 / 160;
  static const _knob = 68 / 160;

  Offset _position(Offset local) =>
      (local - Offset(size / 2, size / 2)) / (size * _travel);

  void _down(PointerDownEvent event) {
    final at = _position(event.localPosition);
    session.touched(
      accepted: session.input.stickDown(event.pointer, at.dx, at.dy),
    );
  }

  void _move(PointerMoveEvent event) {
    final at = _position(event.localPosition);
    session.input.stickMove(event.pointer, at.dx, at.dy);
  }

  @override
  Widget build(BuildContext context) {
    final look = AppLook.of(context);
    return Semantics(
      container: true,
      label: AppLocalizations.of(context).modeJoystick,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _down,
        onPointerMove: _move,
        onPointerUp: (event) => session.input.release(event.pointer),
        onPointerCancel: (event) => session.input.release(event.pointer),
        child: SizedBox.square(
          dimension: size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(
                child: CustomPaint(
                  painter: look.joystickBase(color ?? look.colors.panel),
                ),
              ),
              ListenableBuilder(
                listenable: session.controls,
                builder: (context, _) => _knobAt(context, look),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _knobAt(BuildContext context, AppLook look) {
    final stick = session.input.stick;
    final held = stick.x != 0 || stick.y != 0;
    const reach = _travel / ((1 - _knob) / 2);
    return AnimatedAlign(
      alignment: Alignment(stick.x * reach, stick.y * reach),
      duration: held ? Duration.zero : AppMotion.of(context, AppMotion.quick),
      curve: AppMotion.curve,
      child: Container(
        width: size * _knob,
        height: size * _knob,
        decoration: look.joystickKnob(
          held ? look.colors.knobHeld : look.colors.knob,
        ),
      ),
    );
  }
}
