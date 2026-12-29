import 'dart:math';
import 'dart:ui';

/// All shapes come from fixed seeds: they look drawn by hand, but are the same
/// in every frame and every test.

/// A torn line from left to right around y = 0.
List<Offset> tornLine(
  double width, {
  required int seed,
  required double depth,
  double step = 17,
}) {
  final random = Random(seed);
  double between(double min, double max) =>
      min + (max - min) * random.nextDouble();
  final points = <Offset>[];
  for (var x = 0.0; x < width; x += between(step * .4, step * 1.6)) {
    points.add(Offset(x, between(-depth, depth)));
  }
  return points..add(Offset(width, 0));
}

/// A star with [spikes] uneven points around zero.
Path burst({
  required int spikes,
  required double outer,
  required double inner,
  required int seed,
}) {
  final random = Random(seed);
  final points = [
    for (var i = 0; i < spikes * 2; i++)
      Offset.fromDirection(
        pi * i / spikes - pi / 2,
        i.isEven ? outer - (outer - inner) * .35 * random.nextDouble() : inner,
      ),
  ];
  return Path()..addPolygon(points, true);
}

/// Small nicks near the upper and lower edge, where things get worn.
Path wear(Size size, {required int nicks, required int seed}) {
  final random = Random(seed);
  double between(double min, double max) =>
      min + (max - min) * random.nextDouble();
  final path = Path();
  for (var i = 0; i < nicks; i++) {
    final x = random.nextBool()
        ? between(3, size.width * .2)
        : between(size.width * .72, size.width - 16);
    final y = random.nextBool()
        ? between(4, 8)
        : between(size.height - 12, size.height - 8);
    _nick(path, Offset(x, y), between(5, 14), between(1.5, 3.5));
  }
  return path;
}

/// Longer scratches anywhere in [area].
Path scratches(Rect area, {required int count, required int seed}) {
  final random = Random(seed);
  double between(double min, double max) =>
      min + (max - min) * random.nextDouble();
  final path = Path();
  for (var i = 0; i < count; i++) {
    final at = Offset(
      between(area.left, area.right),
      between(area.top, area.bottom),
    );
    _nick(path, at, between(8, 34), between(2, 4));
  }
  return path;
}

void _nick(Path path, Offset at, double length, double height) => path
  ..moveTo(at.dx, at.dy)
  ..relativeLineTo(length, length * .08 - height * .3)
  ..relativeLineTo(-length * .3, height)
  ..close();
