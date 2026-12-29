import 'package:flutter/widgets.dart';

import '../../data/app_settings.dart';
import '../../session/robot_session.dart';
import 'arrow_pad.dart';
import 'joystick_pad.dart';
import 'tilt_pad.dart';

/// The control for the chosen mode. Pale while driving is locked.
class DrivePad extends StatelessWidget {
  const DrivePad({
    super.key,
    required this.session,
    required this.mode,
    required this.size,
    required this.enabled,
    this.color,
  });

  final RobotSession session;
  final ControlMode mode;
  final double size;
  final bool enabled;

  /// The colour above the picture when missing.
  final Color? color;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: enabled ? 1 : .4,
    child: switch (mode) {
      ControlMode.joystick => JoystickPad(
        session: session,
        size: size,
        color: color,
      ),
      ControlMode.arrows => ArrowPad(
        session: session,
        size: size,
        color: color,
      ),
      ControlMode.tilt => TiltPad(session: session, size: size, color: color),
    },
  );
}
