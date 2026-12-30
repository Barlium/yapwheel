import 'dart:math';

import 'package:flutter/widgets.dart';

import 'halftone.dart';
import 'ink_paths.dart';

Paint inkLine(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeJoin = StrokeJoin.round
  ..strokeWidth = width;

/// A drawing in the middle of its box that never changes and may be larger.
class PaintedDecoration extends Decoration {
  const PaintedDecoration(this.draw, this.values);

  final void Function(Canvas canvas, Rect rect) draw;

  /// Everything that [draw] depends on.
  final List<Object> values;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _DrawnPainter(draw);

  @override
  bool operator ==(Object other) {
    if (other is! PaintedDecoration) return false;
    if (other.values.length != values.length) return false;
    for (var i = 0; i < values.length; i++) {
      if (other.values[i] != values[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(values);
}

class _DrawnPainter extends BoxPainter {
  _DrawnPainter(this.draw);

  final void Function(Canvas canvas, Rect rect) draw;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    canvas.save();
    draw(canvas, offset & configuration.size!);
    canvas.restore();
  }
}

/// A yellow beam with scratches and a torn lower edge.
void drawBeam(
  Canvas canvas,
  Rect rect, {
  required Color color,
  required Color ink,
  required int seed,
  double depth = 3.6,
}) {
  Path band(double y, List<Offset> line) => Path()
    ..addPolygon([
      rect.topLeft,
      for (final point in line) point.translate(rect.left, y),
      rect.topRight,
    ], true);
  canvas
    ..drawPath(
      band(rect.bottom + 3, tornLine(rect.width, seed: seed, depth: depth)),
      Paint()..color = ink,
    )
    ..drawPath(
      band(
        rect.bottom - 3,
        tornLine(rect.width, seed: seed + 1, depth: 1.6, step: 30),
      ),
      Paint()..color = color,
    );
  final worn = Rect.fromLTRB(
    rect.left,
    rect.top + 1,
    rect.right,
    max(rect.top + 1, rect.bottom - 8),
  );
  canvas.drawPath(
    scratches(worn, count: rect.width ~/ 42, seed: seed),
    Paint()..color = ink.withValues(alpha: .78),
  );
}

/// The round base of the joystick with four arrows.
class InkDial extends CustomPainter {
  const InkDial({
    required this.color,
    required this.ink,
    required this.accent,
    required this.mark,
  });

  final Color color, ink, accent, mark;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.width / 2;
    canvas
      ..translate(c, c)
      ..drawCircle(const Offset(3, 3), c - 4, Paint()..color = ink)
      ..drawCircle(Offset.zero, c - 5, Paint()..color = color)
      ..drawCircle(Offset.zero, c - 5, inkLine(ink, 5));
    // A worn ring: long and short strokes.
    final ring = Rect.fromCircle(center: Offset.zero, radius: c - 11);
    final marks = inkLine(mark, 2);
    for (var i = 0; i < 6; i++) {
      canvas
        ..drawArc(ring, i * pi / 3, pi / 3 * .57, false, marks)
        ..drawArc(ring, (i + .66) * pi / 3, pi / 3 * .27, false, marks);
    }
    final arrow = Path()
      ..addPolygon([
        Offset(-13, -c * .73),
        Offset(0, -c * .91),
        Offset(13, -c * .73),
      ], true);
    for (var i = 0; i < 4; i++) {
      canvas
        ..drawPath(arrow, Paint()..color = accent)
        ..drawPath(arrow, inkLine(ink, 3))
        ..rotate(pi / 2);
    }
    for (var i = 0; i < 4; i++) {
      final from = Offset(c * .52 + i * 7, c * .68 - i * 3);
      canvas.drawLine(from, from + const Offset(-9, 10), inkLine(ink, 3));
    }
  }

  @override
  bool shouldRepaint(InkDial old) =>
      old.color != color || old.ink != ink || old.accent != accent;
}

/// A box that fills up with colour behind a slanted edge.
class InkProgress extends CustomPainter {
  const InkProgress({
    required this.share,
    required this.color,
    required this.track,
    required this.ink,
    required this.dots,
  });

  final double share;
  final Color color, track, ink;
  final Halftone dots;

  static const _line = 2.5;
  static const _shadow = 2.0;
  static const _slant = 7.0;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Rect.fromLTRB(
      _line / 2,
      _line / 2,
      size.width - _shadow - _line / 2,
      size.height - _shadow - _line / 2,
    );
    canvas
      ..drawRect(
        box.inflate(_line / 2).translate(_shadow, _shadow),
        Paint()..color = ink,
      )
      ..drawRect(box, Paint()..color = track);
    if (share > 0) {
      final x = box.left + (box.width + _slant) * share;
      final fill = Path()
        ..addPolygon([
          box.topLeft,
          Offset(x, box.top),
          Offset(x - _slant, box.bottom),
          box.bottomLeft,
        ], true);
      canvas
        ..save()
        ..clipRect(box)
        ..drawPath(fill, Paint()..color = color)
        ..save()
        ..clipPath(fill);
      dots.paint(canvas, box);
      canvas
        ..restore()
        ..drawLine(
          Offset(x, box.top),
          Offset(x - _slant, box.bottom),
          inkLine(ink, _line),
        )
        ..restore();
    }
    canvas.drawRect(box, inkLine(ink, _line)..strokeJoin = StrokeJoin.miter);
  }

  @override
  bool shouldRepaint(InkProgress old) =>
      old.share != share || old.color != color;
}

/// The knob of the joystick, drawn for a width of 70.
void drawKnob(Canvas canvas, Rect rect, Color color, Color ink, Color shine) {
  canvas
    ..translate(rect.left, rect.top)
    ..scale(rect.width / 70)
    ..drawCircle(const Offset(38, 38), 31, Paint()..color = ink)
    ..drawCircle(const Offset(34, 34), 31, Paint()..color = color)
    ..drawCircle(const Offset(34, 34), 31, inkLine(ink, 5))
    ..drawArc(
      Rect.fromCircle(center: const Offset(34, 34), radius: 20.5),
      pi * 1.02,
      pi * .45,
      false,
      inkLine(shine, 5)..strokeCap = StrokeCap.round,
    )
    ..drawCircle(const Offset(34, 34), 12, inkLine(ink, 3))
    ..drawLine(const Offset(44, 54), const Offset(52, 45), inkLine(ink, 3))
    ..drawLine(const Offset(50, 54), const Offset(56, 47), inkLine(ink, 3));
}

/// A thick arrow that points up after [quarterTurns] to the left.
class InkArrow extends CustomPainter {
  const InkArrow({
    required this.quarterTurns,
    required this.color,
    required this.ink,
  });

  final int quarterTurns;
  final Color color, ink;

  static final _path = Path()
    ..addPolygon(const [
      Offset(0, -10.5),
      Offset(11, 5.5),
      Offset(4, 5.5),
      Offset(4, 10.5),
      Offset(-4, 10.5),
      Offset(-4, 5.5),
      Offset(-11, 5.5),
    ], true);

  @override
  void paint(Canvas canvas, Size size) => canvas
    ..translate(size.width / 2, size.height / 2)
    ..rotate(-pi / 2 * quarterTurns)
    ..drawPath(_path, Paint()..color = color)
    ..drawPath(_path, inkLine(ink, 3));

  @override
  bool shouldRepaint(InkArrow old) =>
      old.quarterTurns != quarterTurns || old.color != color;
}
