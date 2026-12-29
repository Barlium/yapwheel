import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// The dots of a printed comic, fading out from [from] to [to].
class Halftone {
  const Halftone({
    required this.color,
    required this.opacity,
    required this.from,
    required this.to,
    required this.reach,
  });

  final Color color;
  final double opacity;
  final Alignment from;
  final Alignment to;

  /// Share of the way after which no dot is left.
  final double reach;

  static const _spacing = 6.0;
  static const _radius = 1.5;
  static const _sharpness = 4.0;
  static const _steps = 8;
  static final Map<Color, ui.ImageShader> _tiles = {};

  /// One dot as an endless pattern. Made once, so a whole page costs no more
  /// than a few rectangles.
  static ui.ImageShader _tile(Color color) => _tiles[color] ??= () {
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..scale(_sharpness)
      ..drawCircle(
        const Offset(_spacing / 2, _spacing / 2),
        _radius,
        Paint()..color = color,
      );
    final size = (_spacing * _sharpness).round();
    return ui.ImageShader(
      recorder.endRecording().toImageSync(size, size),
      TileMode.repeated,
      TileMode.repeated,
      Matrix4.diagonal3Values(1 / _sharpness, 1 / _sharpness, 1).storage,
      filterQuality: FilterQuality.medium,
    );
  }();

  /// Paints into [rect]. The caller clips to its shape.
  void paint(Canvas canvas, Rect rect) {
    final start = from.withinRect(rect);
    final way = to.withinRect(rect) - start;
    final end = way.distance * reach;
    final direction = way / way.distance;
    final side = Offset(-direction.dy, direction.dx) * rect.longestSide * 2;
    final paint = Paint()..shader = _tile(color);
    for (var i = 0; i < _steps; i++) {
      final near = start + direction * (end * i / _steps);
      final far = start + direction * (end * (i + 1) / _steps);
      paint.color = Color.fromRGBO(0, 0, 0, opacity * (1 - (i + .5) / _steps));
      canvas.drawPath(
        Path()..addPolygon([
          near + side,
          far + side,
          far - side,
          near - side,
        ], true),
        paint,
      );
    }
  }

  @override
  bool operator ==(Object other) =>
      other is Halftone &&
      other.color == color &&
      other.opacity == opacity &&
      other.from == from &&
      other.to == to &&
      other.reach == reach;

  @override
  int get hashCode => Object.hash(color, opacity, from, to, reach);
}
