import 'package:flutter/widgets.dart';

/// What a text is for. Every look has one style for each.
enum TextRole {
  hero,
  title,
  noticeTitle,
  stepNumber,
  switchName,
  stop,
  speed,
  brand,
  label,
  rowTitle,
  soundName,
  button,
  smallButton,
  strong,
  strongNumber,
  link,
  quietLink,

  /// On the dark bars of the cockpit.
  overlay,
  overlayButton,
  talk,

  /// Sentences above the camera picture.
  message,
  notice,
  body,
  bodySmall,
  tiny,
  lead,
  hint,
  hintNumber,
  rowHint,
  error,
  field,
  mono,
  monoSmall,
}

/// A text style and how its text is shown.
class RoleStyle {
  const RoleStyle(
    this.style, {
    this.isCapitals = false,
    this.tilt = 0,
    this.align,
    this.outline,
  });

  final TextStyle style;

  /// Only shown in capitals. Screen readers get the normal text.
  final bool isCapitals;

  /// In degrees.
  final double tilt;
  final TextAlign? align;

  /// Around light letters.
  final List<Shadow>? outline;
}
