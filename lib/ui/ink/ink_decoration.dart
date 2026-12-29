import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import 'halftone.dart';
import 'ink_paths.dart';

/// Uneven corners, so nothing looks like it came from a ruler.
enum InkCorners {
  first(
    BorderRadius.only(
      topLeft: Radius.elliptical(11, 5),
      topRight: Radius.elliptical(4, 12),
      bottomRight: Radius.elliptical(13, 4),
      bottomLeft: Radius.elliptical(5, 11),
    ),
  ),
  second(
    BorderRadius.only(
      topLeft: Radius.elliptical(5, 11),
      topRight: Radius.elliptical(12, 4),
      bottomRight: Radius.elliptical(4, 12),
      bottomLeft: Radius.elliptical(11, 5),
    ),
  ),
  small(
    BorderRadius.only(
      topLeft: Radius.circular(5),
      topRight: Radius.circular(3),
      bottomRight: Radius.circular(6),
      bottomLeft: Radius.circular(3),
    ),
  ),
  round(BorderRadius.all(Radius.circular(1000)));

  const InkCorners(this.radius);

  final BorderRadius radius;
}

/// A shape with an ink line and a hard shadow to the lower right. The shadow
/// lies outside of the shape and takes no touches.
class InkDecoration extends Decoration {
  const InkDecoration({
    required this.color,
    required this.ink,
    Color? lineColor,
    this.line = thick,
    this.corners = InkCorners.first,
    this.shadow = 0,
    this.halftone,
    this.nicks = 0,
  }) : lineColor = lineColor ?? ink;

  /// Thinner at the left and at the top, like drawn with a brush.
  static const thick = EdgeInsets.fromLTRB(3, 3, 4, 5);
  static const thin = EdgeInsets.all(3);

  final Color color;
  final Color ink;
  final Color lineColor;
  final EdgeInsets line;
  final InkCorners corners;
  final double shadow;
  final Halftone? halftone;

  /// Number of worn spots.
  final int nicks;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _InkPainter(this);

  @override
  bool hitTest(Size size, Offset position, {TextDirection? textDirection}) =>
      corners.radius.toRRect(Offset.zero & size).contains(position);

  @override
  Decoration? lerpFrom(Decoration? a, double t) => a is InkDecoration
      ? InkDecoration(
          color: Color.lerp(a.color, color, t)!,
          ink: ink,
          lineColor: Color.lerp(a.lineColor, lineColor, t),
          line: line,
          corners: corners,
          shadow: lerpDouble(a.shadow, shadow, t)!,
          halftone: halftone,
          nicks: nicks,
        )
      : super.lerpFrom(a, t);

  @override
  bool operator ==(Object other) =>
      other is InkDecoration &&
      other.color == color &&
      other.ink == ink &&
      other.lineColor == lineColor &&
      other.line == line &&
      other.corners == corners &&
      other.shadow == shadow &&
      other.halftone == halftone &&
      other.nicks == nicks;

  @override
  int get hashCode => Object.hash(
    color,
    ink,
    lineColor,
    line,
    corners,
    shadow,
    halftone,
    nicks,
  );
}

class _InkPainter extends BoxPainter {
  _InkPainter(this.look);

  final InkDecoration look;

  static const _wearColor = Color(0x4DFFFFFF);
  Size? _wornSize;
  Path? _worn;

  Path _wear(Size size) {
    if (_wornSize != size) {
      _wornSize = size;
      _worn = wear(size, nicks: look.nicks, seed: size.width.round());
    }
    return _worn!;
  }

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final rect = offset & configuration.size!;
    final outer = look.corners.radius.toRRect(rect);
    final inner = look.corners.radius
        .subtract(
          BorderRadius.only(
            topLeft: Radius.elliptical(look.line.left, look.line.top),
            topRight: Radius.elliptical(look.line.right, look.line.top),
            bottomRight: Radius.elliptical(look.line.right, look.line.bottom),
            bottomLeft: Radius.elliptical(look.line.left, look.line.bottom),
          ),
        )
        .resolve(TextDirection.ltr)
        .toRRect(look.line.deflateRect(rect));
    if (look.shadow > 0) {
      canvas.drawRRect(
        outer.shift(Offset(look.shadow, look.shadow)),
        Paint()..color = look.ink,
      );
    }
    // Half a line below the edge, so nothing shines through between them.
    canvas.drawRRect(inner.inflate(1), Paint()..color = look.color);
    if (look.halftone != null || look.nicks > 0) {
      canvas
        ..save()
        ..clipRRect(inner);
      look.halftone?.paint(canvas, inner.outerRect);
      if (look.nicks > 0) {
        canvas
          ..translate(rect.left, rect.top)
          ..drawPath(_wear(rect.size), Paint()..color = _wearColor);
      }
      canvas.restore();
    }
    canvas.drawDRRect(outer, inner, Paint()..color = look.lineColor);
  }
}
