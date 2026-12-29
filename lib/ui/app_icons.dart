import 'package:flutter/widgets.dart';

import 'look.dart';
import 'svg_path.dart';

/// Line icons of the design, drawn on a 24 x 24 grid.
abstract final class AppIcons {
  static const power = 'M12 3v9M6.5 7a8 8 0 1 0 11 0';
  static const camera =
      'M3 8h4l2-3h6l2 3h4v11H3zM15.6 13a3.6 3.6 0 1 1-7.2 0 '
      '3.6 3.6 0 0 1 7.2 0z';
  static const sliders =
      'M4 7h9M19 7h1M4 17h1M11 17h9M18.6 7a2.6 2.6 0 1 1-5.2 0 '
      '2.6 2.6 0 0 1 5.2 0zM10.6 17a2.6 2.6 0 1 1-5.2 0 2.6 2.6 0 0 1 5.2 0z';
  static const music =
      'M9 18V6l10-2v12M9 18a2.5 2.5 0 1 1-5 0 2.5 2.5 0 0 1 5 0z'
      'M19 16a2.5 2.5 0 1 1-5 0 2.5 2.5 0 0 1 5 0z';
  static const microphone =
      'M12 3a3 3 0 0 1 3 3v5a3 3 0 0 1-6 0v-5a3 3 0 0 1 3-3z'
      'M5.5 11.5a6.5 6.5 0 0 0 13 0M12 18v3';
  static const joystick =
      'M12 15V9M12 9a3 3 0 1 0 0-6 3 3 0 0 0 0 6'
      'M5 21v-3a3 3 0 0 1 3-3h8a3 3 0 0 1 3 3v3z';
  static const arrows = 'M9 3h6v6h6v6h-6v6H9v-6H3V9h6z';
  static const tilt = 'M3.5 11l14-5 3 8-14 5zM3 5l2-2M21 19l-2 2';
  static const up = 'M12 19V5M6 11l6-6 6 6';
  static const left = 'M19 12H5M11 6l-6 6 6 6';
  static const right = 'M5 12h14M13 6l6 6-6 6';
  static const down = 'M12 5v14M6 13l6 6 6-6';
  static const back = 'M15 5l-7 7 7 7';
  static const forward = 'M9 5l7 7-7 7';
  static const check = 'M5 12.5l4.5 4.5L19 7.5';
  static const play = 'M8 5l11 7-11 7z';
  static const pause = 'M8 6v12M16 6v12';
  static const plus = 'M12 5v14M5 12h14';
  static const code = 'M8 7l-5 5 5 5M16 7l5 5-5 5';
  static const pencil = 'M4 20l1-5L16 4l4 4L9 19zM13.5 6.5l4 4';
}

/// Decorative. The button around it carries the label.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.path, {
    super.key,
    this.size = 24,
    this.color,
    this.strokeWidth = 2.2,
  });

  final String path;
  final double size;
  final Color? color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final look = AppLook.of(context);
    final color = this.color ?? DefaultTextStyle.of(context).style.color!;
    return CustomPaint(
      size: Size.square(size),
      painter: _IconPainter(
        path,
        color,
        strokeWidth + look.iconExtraStroke,
        look.iconCap,
        look.iconJoin,
      ),
    );
  }
}

class _IconPainter extends CustomPainter {
  const _IconPainter(
    this.path,
    this.color,
    this.strokeWidth,
    this.cap,
    this.join,
  );

  static final _parsed = <String, Path>{};

  final String path;
  final Color color;
  final double strokeWidth;
  final StrokeCap cap;
  final StrokeJoin join;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    canvas.drawPath(
      _parsed[path] ??= parseSvgPath(path),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = cap
        ..strokeJoin = join,
    );
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.path != path ||
      old.color != color ||
      old.strokeWidth != strokeWidth ||
      old.cap != cap ||
      old.join != join;
}
