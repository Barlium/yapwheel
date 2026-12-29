import 'package:flutter/widgets.dart';

import 'look.dart';
import 'text_role.dart';

export 'text_role.dart' show TextRole;

/// A text in the style that the look has for its [role].
class AppText extends StatelessWidget {
  const AppText(
    this.text,
    this.role, {
    super.key,
    this.color,
    this.align,
    this.maxLines,
    this.scaler,
  });

  final String text;
  final TextRole role;
  final Color? color;
  final TextAlign? align;
  final int? maxLines;
  final TextScaler? scaler;

  static const _degree = 3.141592653589793 / 180;

  /// The style with [color], for widgets that need a plain [TextStyle].
  static TextStyle styleOf(BuildContext context, TextRole role) =>
      _styled(AppLook.of(context).text(role), null);

  static TextStyle _styled(RoleStyle role, Color? color) {
    final style = role.style.copyWith(color: color);
    // Always set: otherwise a dark text takes over the edge of the light one
    // around it.
    final isLight = style.color!.computeLuminance() > .4;
    return style.copyWith(shadows: isLight ? role.outline ?? [] : []);
  }

  static const _large = 25.0;
  static const _largestScale = 1.5;

  /// Headlines are large already. Growing less keeps long words in one piece.
  static TextScaler? _scaler(BuildContext context, RoleStyle role) =>
      role.style.fontSize! < _large
      ? null
      : MediaQuery.textScalerOf(context).clamp(maxScaleFactor: _largestScale);

  @override
  Widget build(BuildContext context) {
    final role = AppLook.of(context).text(this.role);
    final shown = Text(
      role.isCapitals
          // Dart leaves this letter as it is.
          ? text.replaceAll('ß', 'ss').toUpperCase()
          : text,
      semanticsLabel: role.isCapitals ? text : null,
      style: _styled(role, color),
      textAlign: align ?? role.align,
      maxLines: maxLines,
      textScaler: scaler ?? _scaler(context, role),
    );
    if (role.tilt == 0 || AppLook.isPlain(context)) return shown;
    return Transform.rotate(
      angle: role.tilt * _degree,
      alignment: align == null ? Alignment.centerLeft : Alignment.center,
      child: shown,
    );
  }
}
