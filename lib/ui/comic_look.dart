import 'package:flutter/widgets.dart';

import 'clear_look.dart';
import 'palette.dart';
import 'text_role.dart';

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
  focus: _white,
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
class ComicLook extends ClearLook {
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
    color: _ink,
    decoration: TextDecoration.none,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static RoleStyle _loud(
    double size, {
    double height = 1.25,
    double tilt = 0,
    Color? color,
    TextDecoration? decoration,
  }) => RoleStyle(
    _sentence.copyWith(
      fontFamily: 'Anton',
      fontWeight: FontWeight.w400,
      fontSize: size,
      height: height,
      letterSpacing: size * .03,
      color: color,
      decoration: decoration,
    ),
    isCapitals: true,
    tilt: tilt,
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
    TextRole.stepNumber => _loud(21, height: 1, color: _yellow),
    TextRole.switchName => _loud(21, height: 1.2),
    TextRole.stop => _loud(29, height: 1.1, tilt: -3, color: _white),
    TextRole.speed => _loud(26, height: 1.1, color: _yellow),
    TextRole.label || TextRole.rowTitle => _loud(18.5),
    TextRole.button || TextRole.overlayButton => _loud(19, height: 1.2),
    TextRole.smallButton => _loud(17.5, height: 1.2),
    TextRole.strong || TextRole.strongNumber => _loud(17.5),
    TextRole.link ||
    TextRole.quietLink => _loud(16.5, decoration: TextDecoration.underline),
    TextRole.overlay => _loud(16.5, height: 1.2, color: _white),
    TextRole.talk => _loud(16, height: 1.2),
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
}
