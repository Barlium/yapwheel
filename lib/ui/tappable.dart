import 'package:flutter/widgets.dart';

import 'look.dart';
import 'palette.dart';
import 'surface.dart';
import 'tokens.dart';

/// Base of all buttons: touch, keyboard, screen reader and a pressed look.
class Tappable extends StatefulWidget {
  const Tappable({
    super.key,
    required this.label,
    required this.onTap,
    required this.child,
    this.selected,
    this.toggled,
    this.isLink = false,
    this.isFlat = false,
    this.borderRadius = AppRadii.button,
  });

  final String label;

  /// Null disables the button.
  final VoidCallback? onTap;
  final Widget child;
  final bool? selected;
  final bool? toggled;
  final bool isLink;

  /// Nothing below looks like a button that could be pushed in.
  final bool isFlat;
  final double borderRadius;

  @override
  State<Tappable> createState() => _TappableState();
}

class _TappableState extends State<Tappable> {
  bool _pressed = false;
  bool _focused = false;

  void _press(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
    final onTap = widget.onTap;
    final look = AppLook.of(context);
    final isPale =
        _pressed &&
        (widget.isFlat ||
            look.pressShift == 0 ||
            MediaQuery.disableAnimationsOf(context));
    return Semantics(
      container: true,
      button: !widget.isLink,
      link: widget.isLink,
      enabled: onTap != null,
      label: widget.label,
      selected: widget.selected,
      toggled: widget.toggled,
      onTap: onTap,
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: onTap != null,
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => onTap?.call(),
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          onTapDown: onTap == null ? null : (_) => _press(true),
          onTapUp: onTap == null ? null : (_) => _press(false),
          onTapCancel: onTap == null ? null : () => _press(false),
          child: AnimatedOpacity(
            duration: AppMotion.of(context, AppMotion.quick),
            curve: AppMotion.curve,
            opacity: isPale ? .7 : 1,
            child: Pressed(
              isPressed: _pressed && !widget.isFlat,
              child: _focused
                  ? _withFocusRing(widget.child, look.colors)
                  : widget.child,
            ),
          ),
        ),
      ),
    );
  }

  Widget _withFocusRing(Widget child, AppPalette colors) {
    DecoratedBox ring(Widget child, Color color, double width, double align) =>
        DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: Border.all(color: color, width: width, strokeAlign: align),
          ),
          child: child,
        );
    return ring(
      ring(child, colors.focus, 3, BorderSide.strokeAlignInside),
      colors.focusEdge,
      2,
      BorderSide.strokeAlignOutside,
    );
  }
}
