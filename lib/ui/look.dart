import 'package:flutter/widgets.dart';

import 'clear_look.dart';
import 'comic_look.dart';
import 'palette.dart';
import 'text_role.dart';
import 'tokens.dart';

/// What a [Surface] is for. Every look decides how that is drawn.
enum SurfaceKind {
  card,
  dialog,
  notice,
  button,
  outline,
  header,
  tile,
  bar,
  play,
  plate,
  pad,
  stop,
  field,
  toggle,

  /// One of several choices, invisible unless it is chosen.
  segment,
}

/// One filled shape. [radius] and [border] are wishes, a look may have its own.
class SurfaceSpec {
  const SurfaceSpec({
    required this.kind,
    required this.color,
    this.radius = 0,
    this.border,
    this.isRound = false,
    this.isPressed = false,
    this.isPlain = false,
  });

  final SurfaceKind kind;
  final Color color;
  final double radius;
  final BorderSide? border;
  final bool isRound;
  final bool isPressed;

  /// Without decoration, see [AppLook.isPlain].
  final bool isPlain;
}

/// The appearance of the whole app. Features never ask which one is active,
/// they only name what they show.
abstract class AppLook {
  const AppLook();

  static const AppLook clear = ClearLook();
  static const AppLook comic = ComicLook();

  static AppLook of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LookScope>()?.look ?? clear;

  /// With large texts or little space decoration goes first, never texts.
  static bool isPlain(BuildContext context) =>
      hasLargeText(context) || MediaQuery.sizeOf(context).shortestSide <= 320;

  AppPalette get colors;
  RoleStyle text(TextRole role);

  /// Between rows of a card.
  double get lineWidth;

  /// Between the back button and the title.
  double get headerGap;

  /// Below the header of a page.
  double get headerSpace;

  /// Column of the step numbers on the start screen.
  double get stepWidth;

  /// The row with the speed in the upright cockpit.
  EdgeInsets get speedBarMargin;
  EdgeInsets get speedBarPadding;

  /// How far a pressed surface moves. Zero makes it pale instead.
  double get pressShift;
  double get iconExtraStroke;
  StrokeCap get iconCap;
  StrokeJoin get iconJoin;

  Decoration surface(SurfaceSpec spec);

  /// Behind a whole page, its header and above the start of its content.
  Decoration page({required bool isPlain});
  Decoration pageHeader(EdgeInsets screenPadding);
  Decoration pageEdge(EdgeInsets screenPadding);

  Decoration cockpit({required bool isPlain});

  /// Above the camera picture.
  Decoration get pictureFrame;
  Decoration get stepNumber;
  Decoration get switchKnob;
  Decoration statusDot(Color color);
  Decoration joystickKnob(Color color);
  CustomPainter joystickBase(Color color);

  /// A bar that is filled up to [share], from 0 to 1.
  CustomPainter progress(double share);

  /// The arrow that points up after [quarterTurns] to the left.
  Widget driveArrow(String icon, int quarterTurns);

  /// [level] is the own voice from 0 to 1. While talking the drawing may grow
  /// by less than [room], so it never reaches the stop button.
  Decoration talk({
    required Color color,
    required bool isTalking,
    required double level,
    required double room,
  });
}

/// Hands the chosen look down.
class LookScope extends InheritedWidget {
  const LookScope({super.key, required this.look, required super.child});

  final AppLook look;

  @override
  bool updateShouldNotify(LookScope old) => old.look != look;
}
