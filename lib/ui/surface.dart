import 'package:flutter/widgets.dart';

import 'look.dart';
import 'tokens.dart';

export 'look.dart' show SurfaceKind;

/// Tells the surfaces below that a finger is on them.
class Pressed extends InheritedWidget {
  const Pressed({super.key, required this.isPressed, required super.child});

  final bool isPressed;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Pressed>()?.isPressed ?? false;

  @override
  bool updateShouldNotify(Pressed old) => old.isPressed != isPressed;
}

/// A filled shape behind [child], drawn by the look. Works like a [Container].
/// Everything the look draws outside of it is only paint and cannot be touched.
class Surface extends StatelessWidget {
  const Surface({
    super.key,
    required this.kind,
    required this.color,
    this.radius = 0,
    this.border,
    this.isRound = false,
    this.width,
    this.height,
    this.constraints,
    this.padding,
    this.alignment,
    this.duration = Duration.zero,
    this.child,
  });

  final SurfaceKind kind;
  final Color color;
  final double radius;
  final BorderSide? border;
  final bool isRound;
  final double? width;
  final double? height;
  final BoxConstraints? constraints;
  final EdgeInsets? padding;
  final Alignment? alignment;

  /// For changes of the colour.
  final Duration duration;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final look = AppLook.of(context);
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final shift = still || !Pressed.of(context) ? 0.0 : look.pressShift;
    return AnimatedContainer(
      duration: look.pressShift > 0
          ? AppMotion.of(context, AppMotion.quick)
          : duration,
      curve: AppMotion.curve,
      width: width,
      height: height,
      constraints: constraints,
      padding: padding,
      alignment: alignment,
      transform: Matrix4.translationValues(shift, shift, 0),
      decoration: look.surface(
        SurfaceSpec(
          kind: kind,
          color: color,
          radius: radius,
          border: border,
          isRound: isRound,
          isPressed: shift > 0,
          isPlain: AppLook.isPlain(context),
        ),
      ),
      child: child,
    );
  }
}
