import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../../session/robot_session.dart';
import '../../ui/app_text.dart';
import '../../ui/look.dart';
import '../../ui/palette.dart';
import '../../ui/surface.dart';
import '../../ui/svg_path.dart';

/// N-02. Drives by tilting, but only while the finger rests on it.
class TiltPad extends StatelessWidget {
  const TiltPad({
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
    return Semantics(
      container: true,
      button: true,
      label: texts.tiltHoldSemantics,
      excludeSemantics: true,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (event) => session.tiltDown(event.pointer),
        onPointerUp: (event) => session.input.release(event.pointer),
        onPointerCancel: (event) => session.input.release(event.pointer),
        child: ListenableBuilder(
          listenable: session.controls,
          builder: (context, child) => Pressed(
            isPressed: session.input.isTilting,
            child: Surface(
              kind: SurfaceKind.pad,
              width: size,
              height: size,
              padding: const EdgeInsets.all(12),
              color: session.input.isTilting
                  ? colors.panelActive
                  : color ?? colors.panel,
              radius: size * 36 / 160,
              border: BorderSide(color: colors.panelBorder, width: 2),
              child: child!,
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomPaint(
                  size: const Size(92, 62),
                  painter: _PhonePainter(colors),
                ),
                const SizedBox(height: 8),
                AppText(
                  texts.tiltHold,
                  TextRole.overlay,
                  align: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PhonePainter extends CustomPainter {
  const _PhonePainter(this.colors);

  final AppPalette colors;

  static final _turning = parseSvgPath(
    'M9 45C3 36 3 26 8 17M8 17l-5 4M8 17l4 5'
    'M83 17c6 9 6 19 1 28M84 45l5-4M84 45l-4-5',
  );

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = colors.paper
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final phone = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 52, height: 28),
      const Radius.circular(5),
    );
    canvas
      ..drawPath(_turning, line)
      ..translate(46, 31)
      ..rotate(-12 * 3.141592653589793 / 180)
      ..drawRRect(phone, Paint()..color = colors.phoneFill)
      ..drawRRect(
        phone,
        line
          ..color = colors.phoneLine
          ..strokeWidth = 3,
      );
  }

  @override
  bool shouldRepaint(_PhonePainter old) => old.colors != colors;
}
