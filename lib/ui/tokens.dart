import 'package:flutter/widgets.dart';

/// Sizes and motion are the same in every look, colours are in `palette.dart`.
abstract final class AppRadii {
  static const card = 18.0;
  static const largeButton = 16.0;
  static const button = 14.0;
  static const small = 11.0;
}

abstract final class AppSizes {
  /// Smallest touch target.
  static const touch = 48.0;
  static const button = 56.0;

  /// Below this width the cockpit drops labels.
  static const compactCockpit = 700.0;

  /// Lists and forms stay readable on tablets.
  static const maxContentWidth = 560.0;
}

abstract final class AppMotion {
  static const quick = Duration(milliseconds: 120);
  static const normal = Duration(milliseconds: 200);
  static const curve = Curves.easeOut;

  /// Zero when the user asked for reduced motion.
  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}

/// From here on texts go below each other instead of side by side.
bool hasLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) >= 1.4;
