import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../../session/robot_session.dart';
import '../../ui/tokens.dart';

/// N-01. The knob follows the finger directly and springs back when released.
class JoystickPad extends StatelessWidget {
  const JoystickPad({
    super.key,
    required this.session,
    required this.size,
    this.color = AppColors.panel,
  });

  final RobotSession session;
  final double size;
  final Color color;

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
          child: CustomPaint(
            painter: _BasePainter(color),
            child: ListenableBuilder(
              listenable: session.controls,
              builder: (context, _) => _knobAt(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _knobAt(BuildContext context) {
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
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: held ? AppColors.amber : AppColors.paper,
          boxShadow: const [
            BoxShadow(color: Color(0x59000000), offset: Offset(0, 3)),
          ],
        ),
      ),
    );
  }
}

class _BasePainter extends CustomPainter {
  const _BasePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    canvas.drawCircle(center, radius, Paint()..color = color);
    canvas.drawCircle(
      center,
      radius - 1,
      Paint()
        ..color = AppColors.panelBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final chevron = Path()
      ..moveTo(-7, 3.5)
      ..lineTo(0, -3.5)
      ..lineTo(7, 3.5);
    final line = Paint()
      ..color = AppColors.paper
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.translate(center.dx, center.dy);
    for (var i = 0; i < 4; i++) {
      canvas
        ..save()
        ..translate(0, -radius + size.width * .095)
        ..drawPath(chevron, line)
        ..restore()
        ..rotate(3.141592653589793 / 2);
    }
  }

  @override
  bool shouldRepaint(_BasePainter old) => old.color != color;
}
