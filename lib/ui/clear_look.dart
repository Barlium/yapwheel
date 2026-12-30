import 'package:flutter/widgets.dart';

import 'app_icons.dart';
import 'look.dart';
import 'palette.dart';
import 'text_role.dart';

const _ink = Color(0xFF14201F);
const _paper = Color(0xFFF3F6F1);
const _amber = Color(0xFFFFC53D);
const _none = Color(0x00000000);

const _colors = AppPalette(
  ink: _ink,
  ground: Color(0xFFDFE6DD),
  card: Color(0xFFF8FAF5),
  plate: _paper,
  paper: _paper,
  muted: Color(0xFF46544F),
  line: Color(0xFFCFD8CE),
  amber: _amber,
  stop: Color(0xFFC92E12),
  onStop: Color(0xFFFFFFFF),
  ok: Color(0xFF6FD08C),
  error: Color(0xFF8E1F0B),
  focus: _amber,
  focusEdge: _none,
  cockpit: _ink,
  // Ink at 86 %.
  bar: Color(0xDB14201F),
  speedBar: _none,
  tile: Color(0xDB14201F),
  tileSolid: Color(0xFF22302E),
  // Ink at 62 %.
  panel: Color(0x9E14201F),
  panelSolid: Color(0xFF22302E),
  panelBorder: Color(0xBFF3F6F1),
  panelActive: Color(0xFF8A5F00),
  knob: _paper,
  knobHeld: _amber,
  talkOn: _amber,
  modeOn: _paper,
  phoneFill: _none,
  phoneLine: _paper,
  batteryFill: _paper,
  outlineFill: _none,
  darkButton: _ink,
  onDarkButton: _paper,
  headerButton: _none,
  onHeaderButton: _ink,
  playIdle: _ink,
  choiceOn: _ink,
  onChoice: _paper,
  runPlate: _ink,
  runName: _paper,
  onPlate: Color(0xFFE4EAE1),
  field: Color(0xFFFFFFFF),
  fieldBorder: Color(0xFF6B7A74),
  fieldFocus: _ink,
  slider: _ink,
  sliderTrack: Color(0xFFCFD8CE),
  sliderLine: _none,
  barSliderTrack: Color(0xFF5A6664),
  switchOn: _ink,
  switchOff: Color(0xFF6B7A74),
  stepIdle: Color(0xFFB4C1B4),
);

/// Calm: flat, round, few colours.
class ClearLook extends AppLook {
  const ClearLook();

  static const _display = 'Gabarito';
  static const _label = 'Gabarito';
  static const _text = 'Figtree';
  static const _displayWeight = FontWeight.w800;

  static const _tabular = [FontFeature.tabularFigures()];
  static const _body = TextStyle(
    fontFamily: _text,
    fontWeight: FontWeight.w500,
    fontSize: 16,
    height: 1.4,
    color: _ink,
    decoration: TextDecoration.none,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static TextStyle _big(double size, {double height = 1, Color? color}) =>
      _body.copyWith(
        fontFamily: _display,
        fontWeight: _displayWeight,
        fontSize: size,
        height: height,
        color: color,
      );

  static TextStyle _bold(double size, {double height = 1.4}) => _body.copyWith(
    fontFamily: _label,
    fontWeight: FontWeight.w700,
    fontSize: size,
    height: height,
  );

  static final _hint = _body.copyWith(fontSize: 15, color: _colors.muted);
  static final _overlay = _body.copyWith(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: _paper,
    fontFeatures: _tabular,
    height: 1.25,
  );
  static final _mono = _body.copyWith(
    fontFamily: 'Menlo',
    fontFamilyFallback: const ['monospace', _text],
    fontSize: 15,
    height: 1.6,
  );

  static final _roles = {
    for (final role in TextRole.values) role: RoleStyle(_style(role)),
  };

  static TextStyle _style(TextRole role) => switch (role) {
    TextRole.hero => _big(38),
    TextRole.title => _big(26),
    TextRole.noticeTitle => _big(25, height: 1.1),
    TextRole.stepNumber => _big(30),
    TextRole.switchName => _big(23),
    TextRole.stop => _big(25, color: _colors.onStop),
    TextRole.speed => _big(23, color: _paper).copyWith(fontFeatures: _tabular),
    TextRole.brand || TextRole.label => _bold(17),
    TextRole.rowTitle || TextRole.soundName => _bold(18, height: 1.25),
    TextRole.button => _bold(18, height: 1.2),
    TextRole.smallButton => _bold(16, height: 1.2),
    TextRole.strong => _bold(16),
    TextRole.strongNumber => _bold(16).copyWith(fontFeatures: _tabular),
    TextRole.link => _bold(16).copyWith(decoration: TextDecoration.underline),
    TextRole.quietLink => _body.copyWith(
      fontWeight: FontWeight.w600,
      decoration: TextDecoration.underline,
    ),
    TextRole.overlay => _overlay,
    TextRole.overlayButton => _overlay.copyWith(fontSize: 16),
    TextRole.talk => _overlay.copyWith(
      fontFamily: _label,
      fontWeight: FontWeight.w700,
      color: _ink,
    ),
    TextRole.message => _overlay.copyWith(color: _ink),
    TextRole.notice => _body.copyWith(fontWeight: FontWeight.w600),
    TextRole.body => _body,
    TextRole.bodySmall => _body.copyWith(fontSize: 15),
    TextRole.tiny => _body.copyWith(fontSize: 14),
    TextRole.lead => _body.copyWith(fontSize: 18),
    TextRole.hint => _hint,
    TextRole.hintNumber => _hint.copyWith(fontFeatures: _tabular),
    TextRole.rowHint => _hint.copyWith(height: 1.35),
    TextRole.error => _hint.copyWith(
      color: _colors.error,
      fontWeight: FontWeight.w600,
    ),
    TextRole.field => _body.copyWith(fontSize: 18, fontFeatures: _tabular),
    TextRole.mono => _mono,
    TextRole.monoSmall => _mono.copyWith(fontSize: 13),
  };

  @override
  AppPalette get colors => _colors;

  @override
  RoleStyle text(TextRole role) => _roles[role]!;

  @override
  double get lineWidth => 1;

  @override
  double get headerGap => 4;

  @override
  double get headerSpace => 0;

  @override
  double get stepWidth => 30;

  @override
  EdgeInsets get speedBarMargin => const EdgeInsets.fromLTRB(20, 0, 12, 0);

  @override
  EdgeInsets get speedBarPadding => EdgeInsets.zero;

  @override
  double get pressShift => 0;

  @override
  double get iconExtraStroke => 0;

  @override
  StrokeCap get iconCap => StrokeCap.round;

  @override
  StrokeJoin get iconJoin => StrokeJoin.round;

  @override
  Decoration surface(SurfaceSpec spec) => BoxDecoration(
    color: spec.color,
    shape: spec.isRound ? BoxShape.circle : BoxShape.rectangle,
    borderRadius: spec.isRound ? null : BorderRadius.circular(spec.radius),
    border: switch (spec.border) {
      final side? => Border.fromBorderSide(side),
      null => null,
    },
  );

  static const _nothing = BoxDecoration();

  @override
  Decoration page({required bool isPlain}) =>
      BoxDecoration(color: _colors.ground);

  @override
  Decoration pageHeader(EdgeInsets screenPadding) => _nothing;

  @override
  Decoration pageEdge(EdgeInsets screenPadding) => _nothing;

  @override
  Decoration cockpit({required bool isPlain}) =>
      BoxDecoration(color: _colors.cockpit);

  @override
  Decoration get pictureFrame => _nothing;

  @override
  Decoration get stepNumber => _nothing;

  @override
  Decoration get switchKnob => statusDot(const Color(0xFFFFFFFF));

  @override
  Decoration statusDot(Color color) =>
      BoxDecoration(shape: BoxShape.circle, color: color);

  @override
  Decoration joystickKnob(Color color) => BoxDecoration(
    shape: BoxShape.circle,
    color: color,
    boxShadow: const [
      BoxShadow(color: Color(0x59000000), offset: Offset(0, 3)),
    ],
  );

  @override
  CustomPainter joystickBase(Color color) => _JoystickBase(color);

  @override
  CustomPainter progress(double share) => _ProgressLine(share);

  @override
  Widget driveArrow(String icon, int quarterTurns) =>
      AppIcon(icon, color: _paper, strokeWidth: 2.8);

  static const _smallestRing = 4.0;
  static const _ringGrowth = 10.0;

  @override
  Decoration talk({
    required Color color,
    required bool isTalking,
    required double level,
    required double room,
  }) => BoxDecoration(
    shape: BoxShape.circle,
    color: color,
    boxShadow: [
      if (isTalking)
        BoxShadow(
          color: _amber.withValues(alpha: .45),
          spreadRadius: _smallestRing + _ringGrowth * level,
        ),
    ],
  );
}

class _ProgressLine extends CustomPainter {
  const _ProgressLine(this.share);

  final double share;

  static const _thickness = 8.0;

  @override
  void paint(Canvas canvas, Size size) {
    void line(double width, Color color) => canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, (size.height - _thickness) / 2, width, _thickness),
        const Radius.circular(_thickness / 2),
      ),
      Paint()..color = color,
    );
    line(size.width, _colors.sliderTrack);
    // Never narrower than round.
    if (share > 0) {
      line(_thickness + (size.width - _thickness) * share, _colors.slider);
    }
  }

  @override
  bool shouldRepaint(_ProgressLine old) => old.share != share;
}

class _JoystickBase extends CustomPainter {
  const _JoystickBase(this.color);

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
        ..color = _colors.panelBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final chevron = Path()
      ..moveTo(-7, 3.5)
      ..lineTo(0, -3.5)
      ..lineTo(7, 3.5);
    final line = Paint()
      ..color = _paper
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
  bool shouldRepaint(_JoystickBase old) => old.color != color;
}
