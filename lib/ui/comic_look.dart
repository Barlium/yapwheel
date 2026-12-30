import 'dart:math';

import 'package:flutter/widgets.dart';

import 'ink/halftone.dart';
import 'ink/ink_decoration.dart';
import 'ink/ink_paths.dart';
import 'ink/ink_shapes.dart';
import 'look.dart';
import 'palette.dart';
import 'text_role.dart';
import 'tokens.dart';

const _ink = Color(0xFF15110E);
const _yellow = Color(0xFFF7B917);
const _blue = Color(0xFF1E6390);
const _steel = Color(0xFF33424B);
const _card = Color(0xFFF2F3EC);
const _white = Color(0xFFFFFFFF);
const _gray = Color(0xFF8C989C);

const _colors = AppPalette(
  ink: _ink,
  ground: Color(0xFFB9C5C9),
  card: _card,
  plate: _card,
  paper: _white,
  muted: Color(0xFF3E4A4F),
  line: _ink,
  amber: _yellow,
  stop: Color(0xFFC4240F),
  onStop: _white,
  ok: Color(0xFF8FD14F),
  error: Color(0xFF8E1F0B),
  focus: _blue,
  focusEdge: _white,
  cockpit: Color(0xFF26323A),
  bar: _steel,
  speedBar: _steel,
  tile: _blue,
  tileSolid: _blue,
  panel: _steel,
  panelSolid: _steel,
  panelBorder: _ink,
  panelActive: _blue,
  knob: _yellow,
  knobHeld: Color(0xFFFFD75E),
  talkOn: _white,
  modeOn: _yellow,
  phoneFill: _yellow,
  phoneLine: _ink,
  batteryFill: Color(0xFF8FD14F),
  outlineFill: _card,
  darkButton: _yellow,
  onDarkButton: _ink,
  headerButton: _blue,
  onHeaderButton: _white,
  playIdle: _blue,
  choiceOn: _yellow,
  onChoice: _ink,
  runPlate: _steel,
  runName: _yellow,
  onPlate: Color(0xFFD5DAD8),
  field: _white,
  fieldBorder: _ink,
  fieldFocus: _blue,
  slider: _blue,
  sliderTrack: Color(0xFFD5DAD8),
  sliderLine: _ink,
  barSliderTrack: Color(0xFF5B6B75),
  switchOn: _yellow,
  switchOff: _gray,
  stepIdle: _gray,
);

/// Loud: ink lines, hard shadows, dots and torn edges like in a printed comic.
class ComicLook extends AppLook {
  const ComicLook();

  /// Light letters keep readable on every colour with an edge of ink.
  static const _outline = [
    Shadow(color: _ink, offset: Offset(2, 2)),
    Shadow(color: _ink, offset: Offset(-1, -1)),
    Shadow(color: _ink, offset: Offset(1, -1)),
    Shadow(color: _ink, offset: Offset(-1, 1)),
  ];

  static const _sentence = TextStyle(
    fontFamily: 'Oswald',
    fontWeight: FontWeight.w500,
    fontSize: 16,
    height: 1.4,
    letterSpacing: 0,
    color: _ink,
    decoration: TextDecoration.none,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static RoleStyle _loud(
    double size, {
    double height = 1.25,
    double tilt = 0,
    Color? color,
    TextAlign? align,
  }) => RoleStyle(
    _sentence.copyWith(
      fontFamily: 'Anton',
      fontWeight: FontWeight.w400,
      fontSize: size,
      height: height,
      letterSpacing: size * .03,
      color: color,
    ),
    isCapitals: true,
    tilt: tilt,
    align: align,
    outline: _outline,
  );

  static RoleStyle _calm(
    double size, {
    double height = 1.4,
    bool isBold = false,
    Color? color,
  }) => RoleStyle(
    _sentence.copyWith(
      fontSize: size,
      height: height,
      fontWeight: isBold ? FontWeight.w600 : null,
      color: color,
    ),
  );

  static final _roles = {
    for (final role in TextRole.values) role: _style(role),
  };

  static RoleStyle _style(TextRole role) => switch (role) {
    TextRole.hero => _loud(38, height: 1.12),
    TextRole.title => _loud(29, height: 1.1, tilt: -2),
    TextRole.brand => _loud(27, height: 1.1, tilt: -2),
    TextRole.noticeTitle => _loud(25, height: 1.15),
    TextRole.stepNumber => _loud(
      21,
      height: 1,
      color: _yellow,
      align: TextAlign.center,
    ),
    TextRole.switchName => _loud(21, height: 1.2),
    TextRole.stop => _loud(29, height: 1.1, tilt: -3, color: _white),
    TextRole.speed => _loud(26, height: 1.1, color: _yellow),
    TextRole.label || TextRole.rowTitle => _loud(18.5),
    TextRole.button || TextRole.overlayButton => _loud(19, height: 1.2),
    TextRole.smallButton => _loud(17.5, height: 1.2),
    TextRole.strong || TextRole.strongNumber => _loud(17.5),
    TextRole.link || TextRole.quietLink => RoleStyle(
      _sentence.copyWith(
        fontWeight: FontWeight.w600,
        decoration: TextDecoration.underline,
      ),
    ),
    TextRole.overlay => _loud(16.5, height: 1.2, color: _white),
    TextRole.talk => _loud(14.5, height: 1.2),
    TextRole.soundName => _calm(18, height: 1.25, isBold: true),
    TextRole.message => _calm(15.5, height: 1.25, isBold: true),
    TextRole.notice => _calm(16, isBold: true),
    TextRole.body => _calm(16),
    TextRole.bodySmall => _calm(15),
    TextRole.tiny => _calm(14),
    TextRole.lead => _calm(18),
    TextRole.hint || TextRole.hintNumber => _calm(15, color: _colors.muted),
    TextRole.rowHint => _calm(15, height: 1.35, color: _colors.muted),
    TextRole.error => _calm(15, isBold: true, color: _colors.error),
    TextRole.field => _calm(18, isBold: true),
    TextRole.mono || TextRole.monoSmall => RoleStyle(
      _sentence.copyWith(
        fontFamily: 'Menlo',
        fontFamilyFallback: const ['monospace', 'Figtree'],
        fontSize: role == TextRole.mono ? 15 : 13,
        height: 1.6,
      ),
    ),
  };

  @override
  AppPalette get colors => _colors;

  @override
  RoleStyle text(TextRole role) => _roles[role]!;

  @override
  double get lineWidth => 2.5;

  @override
  double get headerGap => 14;

  @override
  double get headerSpace => 8;

  @override
  double get stepWidth => 40;

  @override
  EdgeInsets get speedBarMargin => const EdgeInsets.symmetric(horizontal: 18);

  @override
  EdgeInsets get speedBarPadding => const EdgeInsets.fromLTRB(14, 0, 6, 0);

  @override
  double get pressShift => 2;

  @override
  double get iconExtraStroke => .5;

  @override
  StrokeCap get iconCap => StrokeCap.square;

  @override
  StrokeJoin get iconJoin => StrokeJoin.miter;

  static const _buttonDots = Halftone(
    color: _ink,
    opacity: .28,
    from: Alignment.bottomRight,
    to: Alignment.topLeft,
    reach: .4,
  );
  static const _stopDots = Halftone(
    color: _ink,
    opacity: .35,
    from: Alignment.bottomRight,
    to: Alignment.topLeft,
    reach: .62,
  );
  static const _pageDots = [
    Halftone(
      color: _ink,
      opacity: .16,
      from: Alignment.topRight,
      to: Alignment.bottomLeft,
      reach: .42,
    ),
    Halftone(
      color: _ink,
      opacity: .16,
      from: Alignment.bottomLeft,
      to: Alignment.topRight,
      reach: .38,
    ),
  ];
  static const _cockpitDots = Halftone(
    color: _ink,
    opacity: .55,
    from: Alignment.bottomCenter,
    to: Alignment.topCenter,
    reach: .58,
  );

  static const _stopLine = EdgeInsets.fromLTRB(4, 4, 4, 6);

  @override
  Decoration surface(SurfaceSpec spec) {
    final isLarge = spec.radius >= AppRadii.button;
    final shadow = switch (spec.kind) {
      SurfaceKind.dialog => 6.0,
      SurfaceKind.card || SurfaceKind.stop => 4.0,
      SurfaceKind.button || SurfaceKind.outline => isLarge ? 4.0 : 3.0,
      SurfaceKind.plate || SurfaceKind.play => 2.0,
      SurfaceKind.field || SurfaceKind.toggle || SurfaceKind.segment => 0.0,
      _ => 3.0,
    };
    return InkDecoration(
      color: spec.color,
      ink: _ink,
      lineColor: spec.kind == SurfaceKind.segment
          ? _ink.withValues(alpha: spec.color.a)
          : spec.border?.color,
      line: switch (spec.kind) {
        SurfaceKind.stop => _stopLine,
        SurfaceKind.plate ||
        SurfaceKind.field ||
        SurfaceKind.toggle ||
        SurfaceKind.segment => InkDecoration.thin,
        _ => InkDecoration.thick,
      },
      corners: switch (spec.kind) {
        SurfaceKind.stop ||
        SurfaceKind.button ||
        SurfaceKind.outline => InkCorners.second,
        _ => InkCorners.first,
      },
      shadow: spec.isPressed ? shadow - pressShift : shadow,
      halftone: switch (spec.kind) {
        _ when spec.isPlain => null,
        SurfaceKind.stop => _stopDots,
        SurfaceKind.button => _buttonDots,
        _ => null,
      },
      nicks: switch (spec.kind) {
        _ when spec.isPlain => 0,
        SurfaceKind.tile || SurfaceKind.header => 4,
        SurfaceKind.bar => 5,
        _ => 0,
      },
    );
  }

  @override
  Decoration page({required bool isPlain}) => PaintedDecoration((canvas, rect) {
    canvas.drawRect(rect, Paint()..color = _colors.ground);
    if (isPlain) return;
    canvas.clipRect(rect);
    for (final dots in _pageDots) {
      dots.paint(canvas, rect);
    }
    final area = Rect.fromLTRB(
      rect.left,
      rect.top + 130,
      rect.right,
      max(rect.top + 130, rect.bottom),
    );
    canvas.drawPath(
      scratches(area, count: area.width * area.height ~/ 17000, seed: 8),
      Paint()..color = _ink.withValues(alpha: .14),
    );
  }, [_colors.ground, isPlain]);

  static const _beamSeed = 21;

  @override
  Decoration pageHeader(EdgeInsets screenPadding) =>
      PaintedDecoration((canvas, rect) {
        final beam = Rect.fromLTRB(
          rect.left - screenPadding.left,
          rect.top - screenPadding.top,
          rect.right + screenPadding.right,
          rect.bottom,
        );
        canvas
          ..drawRect(beam, Paint()..color = _yellow)
          ..drawPath(
            scratches(
              Rect.fromLTRB(beam.left, beam.top, beam.right, rect.top + 4),
              count: beam.width ~/ 42,
              seed: _beamSeed,
            ),
            Paint()..color = _ink.withValues(alpha: .78),
          );
      }, [screenPadding]);

  /// Above the content, so it scrolls below the torn edge.
  @override
  Decoration pageEdge(EdgeInsets screenPadding) =>
      PaintedDecoration((canvas, rect) {
        drawBeam(
          canvas,
          Rect.fromLTRB(
            rect.left - screenPadding.left,
            rect.top - 2,
            rect.right + screenPadding.right,
            rect.top + 3,
          ),
          color: _yellow,
          ink: _ink,
          seed: _beamSeed,
          depth: 3,
        );
      }, [screenPadding]);

  @override
  Decoration cockpit({required bool isPlain}) =>
      PaintedDecoration((canvas, rect) {
        canvas.drawRect(rect, Paint()..color = _colors.cockpit);
        if (isPlain) return;
        canvas.clipRect(rect);
        _cockpitDots.paint(canvas, rect);
      }, [_colors.cockpit, isPlain]);

  static const _beam = 8.0;

  @override
  Decoration get pictureFrame => const PaintedDecoration(_drawFrame, ['frame']);

  static void _drawFrame(Canvas canvas, Rect rect) {
    void beam(int seed) => drawBeam(
      canvas,
      Rect.fromLTWH(0, 0, rect.width, _beam),
      color: _yellow,
      ink: _ink,
      seed: seed,
    );
    canvas
      ..clipRect(rect)
      ..save()
      ..translate(rect.left, rect.top);
    beam(3);
    canvas
      ..restore()
      ..translate(rect.left, rect.bottom)
      ..scale(1, -1);
    beam(9);
  }

  @override
  Decoration get stepNumber => const PaintedDecoration(_drawStep, ['step']);

  static void _drawStep(Canvas canvas, Rect rect) => canvas
    ..translate(rect.center.dx, rect.center.dy)
    ..drawPath(
      burst(
        spikes: 9,
        outer: max(20, rect.shortestSide * .75),
        inner: max(16, rect.shortestSide * .6),
        seed: 4,
      ),
      Paint()..color = _ink,
    );

  @override
  Decoration get switchKnob => const InkDecoration(
    color: _white,
    ink: _ink,
    line: InkDecoration.thin,
    corners: InkCorners.small,
  );

  @override
  Decoration statusDot(Color color) => PaintedDecoration(
    (canvas, rect) => canvas
      ..drawCircle(rect.center, 8.5, Paint()..color = _white)
      ..drawCircle(rect.center, 6.5, Paint()..color = _ink)
      ..drawCircle(rect.center, 4.5, Paint()..color = color),
    [color],
  );

  @override
  Decoration joystickKnob(Color color) => PaintedDecoration(
    (canvas, rect) => drawKnob(canvas, rect, color, _ink, _white),
    ['knob', color],
  );

  @override
  CustomPainter joystickBase(Color color) => InkDial(
    color: color,
    ink: _ink,
    accent: _yellow,
    mark: const Color(0xFF8FA3AD),
  );

  @override
  CustomPainter progress(double share) => InkProgress(
    share: share,
    color: _yellow,
    track: _colors.sliderTrack,
    ink: _ink,
    dots: _buttonDots,
  );

  @override
  Widget driveArrow(String icon, int quarterTurns) => SizedBox.square(
    dimension: 28,
    child: CustomPaint(
      painter: InkArrow(quarterTurns: quarterTurns, color: _yellow, ink: _ink),
    ),
  );

  static const _talkLine = EdgeInsets.fromLTRB(4, 4, 5, 6);

  @override
  Decoration talk({
    required Color color,
    required bool isTalking,
    required double level,
    required double room,
  }) => PaintedDecoration((canvas, rect) {
    if (isTalking) {
      final small = rect.width / 2 + 1;
      // The line around it and the shadow of the stop button need space too.
      final largest = rect.width / 2 + max(1, room - 6);
      final outer = small + (largest - small) * level.clamp(0, 1);
      final star = burst(
        spikes: 18,
        outer: outer,
        inner: outer * .88,
        seed: 4,
      ).shift(rect.center);
      canvas
        ..drawPath(star, Paint()..color = _yellow)
        ..drawPath(star, inkLine(_ink, 3));
    }
    // While talking the disc makes room for the star.
    final disc = isTalking ? rect.deflate(5) : rect;
    InkDecoration(
        color: color,
        ink: _ink,
        line: _talkLine,
        corners: InkCorners.round,
        shadow: isTalking ? 0 : 3,
      ).createBoxPainter()
      ..paint(canvas, disc.topLeft, ImageConfiguration(size: disc.size))
      ..dispose();
  }, [color, isTalking, level, room]);
}
