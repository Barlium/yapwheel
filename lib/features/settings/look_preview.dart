import 'package:flutter/widgets.dart';

import '../../data/app_settings.dart';
import '../../ui/svg_path.dart';

/// A small drawing of the cockpit. Shows a look that is not active, so it has
/// colours of its own.
class LookPreview extends StatelessWidget {
  const LookPreview(this.look, {super.key});

  final LookChoice look;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: _size.width / _size.height,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: CustomPaint(
        painter: _PreviewPainter(switch (look) {
          LookChoice.clear => _clear,
          LookChoice.comic => _comic,
        }),
      ),
    ),
  );
}

const _size = Size(150, 72);

class _Shape {
  _Shape(String path, this.color, [this.line = 0]) : path = parseSvgPath(path);

  final Path path;
  final Color color;

  /// Width of the line around it.
  final double line;
}

String _circle(double x, double y, double radius) =>
    'M${x - radius} ${y}a$radius $radius 0 0 1 ${radius * 2} 0'
    'a$radius $radius 0 0 1 ${-radius * 2} 0z';

String _box(double x, double y, double width, double height, double r) =>
    'M${x + r} ${y}h${width - 2 * r}a$r $r 0 0 1 $r $r'
    'v${height - 2 * r}a$r $r 0 0 1 ${-r} ${r}h${2 * r - width}'
    'a$r $r 0 0 1 ${-r} ${-r}v${2 * r - height}a$r $r 0 0 1 $r ${-r}z';

final _clear = [
  _Shape('M0 0h150v42H0z', const Color(0xFFB4C4B8)),
  _Shape('M0 42h150v30H0z', const Color(0xFFA98A66)),
  _Shape(_box(7, 6, 34, 10, 4), const Color(0xFF14201F)),
  _Shape(_circle(26, 48, 18), const Color(0xB314201F)),
  _Shape(_circle(26, 48, 8), const Color(0xFFF3F6F1)),
  _Shape(_box(116, 22, 27, 15, 5), const Color(0xFFC92E12)),
  _Shape(_circle(129.5, 54, 12), const Color(0xFFF3F6F1)),
  _Shape(_box(54, 55, 52, 11, 4), const Color(0xFF14201F)),
];

final _comic = [
  _Shape('M0 0h150v44H0z', const Color(0xFFE9A24A)),
  _Shape('M44 44l10-20 24-3 10 23z', const Color(0xFFA9502B), 2.5),
  _Shape('M-3 44h156v31H-3z', const Color(0xFFCF9350), 2.5),
  _Shape('M0 0h150v4l-20 2-30-2-40 3-60-2z', const Color(0xFFF7B917), 2),
  _Shape('M7 11l34-1 1 10-34 2z', const Color(0xFF1E6390), 2.5),
  _Shape(_circle(26, 49, 17), const Color(0xFF33424B), 3),
  _Shape(_circle(26, 49, 8), const Color(0xFFF7B917), 2.5),
  _Shape('M115 22l28-1 1 15-28 2z', const Color(0xFFC4240F), 3),
  _Shape(_circle(129.5, 54, 11), const Color(0xFFFFFFFF), 3),
  _Shape('M54 56l52-1v11l-52 1z', const Color(0xFF33424B), 2.5),
];

class _PreviewPainter extends CustomPainter {
  const _PreviewPainter(this.shapes);

  final List<_Shape> shapes;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _size.width);
    for (final shape in shapes) {
      canvas.drawPath(shape.path, Paint()..color = shape.color);
      if (shape.line == 0) continue;
      canvas.drawPath(
        shape.path,
        Paint()
          ..color = const Color(0xFF15110E)
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = shape.line,
      );
    }
  }

  @override
  bool shouldRepaint(_PreviewPainter old) => old.shapes != shapes;
}
