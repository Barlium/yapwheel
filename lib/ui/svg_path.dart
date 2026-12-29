import 'dart:ui';

/// Reads the part of the SVG path language that the icons use:
/// M, L, H, V, A, C and Z, absolute and relative.
Path parseSvgPath(String data) => _SvgPathReader(data).read();

class _SvgPathReader {
  _SvgPathReader(String data)
    : _tokens = RegExp(r'[a-zA-Z]|-?(?:\d+\.?\d*|\.\d+)')
          .allMatches(data)
          .map((match) => match[0]!)
          .toList();

  final List<String> _tokens;
  final _path = Path();
  int _next = 0;
  Offset _at = Offset.zero;
  Offset _start = Offset.zero;

  Path read() {
    var command = '';
    while (_next < _tokens.length) {
      if (_tokens[_next].contains(RegExp('[a-zA-Z]'))) {
        command = _tokens[_next++];
      }
      _draw(command);
      // Further numbers after a move are lines.
      if (command == 'M') command = 'L';
      if (command == 'm') command = 'l';
    }
    return _path;
  }

  double _number() => double.parse(_tokens[_next++]);

  void _draw(String command) {
    final isRelative = command == command.toLowerCase();
    final base = isRelative ? _at : Offset.zero;
    Offset point() => base + Offset(_number(), _number());
    switch (command.toUpperCase()) {
      case 'M':
        _at = _start = point();
        _path.moveTo(_at.dx, _at.dy);
      case 'L':
        _lineTo(point());
      case 'H':
        _lineTo(Offset(base.dx + _number(), _at.dy));
      case 'V':
        _lineTo(Offset(_at.dx, base.dy + _number()));
      case 'C':
        final (a, b, end) = (point(), point(), point());
        _path.cubicTo(a.dx, a.dy, b.dx, b.dy, end.dx, end.dy);
        _at = end;
      case 'A':
        final radius = Radius.elliptical(_number(), _number());
        final rotation = _number();
        final largeArc = _number() == 1, clockwise = _number() == 1;
        _at = point();
        _path.arcToPoint(
          _at,
          radius: radius,
          rotation: rotation,
          largeArc: largeArc,
          clockwise: clockwise,
        );
      case 'Z':
        _path.close();
        _at = _start;
      default:
        throw FormatException('Unknown path command "$command"');
    }
  }

  void _lineTo(Offset point) {
    _at = point;
    _path.lineTo(_at.dx, _at.dy);
  }
}
