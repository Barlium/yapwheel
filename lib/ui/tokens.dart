import 'package:flutter/widgets.dart';

/// Colours of the design system.
abstract final class AppColors {
  static const ink = Color(0xFF14201F);
  static const ground = Color(0xFFDFE6DD);
  static const card = Color(0xFFF8FAF5);
  static const paper = Color(0xFFF3F6F1);
  static const muted = Color(0xFF46544F);
  static const line = Color(0xFFCFD8CE);

  /// Main action, active state, warnings. Text on it is always [ink].
  static const amber = Color(0xFFFFC53D);

  /// Only for the stop button. Text on it is always [onStop].
  static const stop = Color(0xFFC92E12);
  static const onStop = Color(0xFFFFFFFF);
  static const ok = Color(0xFF6FD08C);

  /// Bars above the camera picture: ink at 86 %.
  static const overlay = Color(0xDB14201F);

  /// Joystick, arrows and tilt button: ink at 62 %.
  static const panel = Color(0x9E14201F);

  /// Solid counterpart of [panel] below the picture in portrait.
  static const panelSolid = Color(0xFF22302E);
  static const panelBorder = Color(0xBFF3F6F1);
  static const panelActive = Color(0xFF8A5F00);
  static const quietTile = Color(0xFFE4EAE1);
  static const fieldBorder = Color(0xFF6B7A74);
  static const switchOff = Color(0xFF6B7A74);
  static const stepIdle = Color(0xFFB4C1B4);
  static const white = Color(0xFFFFFFFF);
  static const error = Color(0xFF8E1F0B);
}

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
