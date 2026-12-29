import 'package:flutter/widgets.dart';

import '../../data/app_settings.dart';
import '../../l10n/app_localizations.dart';
import '../../session/robot_session.dart';
import '../../ui/app_icons.dart';
import '../../ui/app_slider.dart';
import '../../ui/app_text.dart';
import '../../ui/look.dart';
import '../../ui/surface.dart';
import '../../ui/tappable.dart';
import '../../ui/tokens.dart';

/// F-09: speed from 1 up to the limit (N-07).
class SpeedControl extends StatelessWidget {
  const SpeedControl({super.key, required this.session, this.showLabel = true});

  final RobotSession session;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final settings = session.settings.value;
    final colors = AppLook.of(context).colors;
    return Row(
      children: [
        if (showLabel) ...[
          ExcludeSemantics(
            child: AppText(
              texts.speed,
              TextRole.overlay,
              scaler: MediaQuery.textScalerOf(context)
                  .clamp(maxScaleFactor: 1.3),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: AppSlider(
            label: texts.speed,
            value: settings.strength,
            min: 1,
            max: settings.strengthLimit,
            activeColor: colors.amber,
            trackColor: colors.barSliderTrack,
            onChanged: (value) =>
                session.settings.update(settings.copyWith(strength: value)),
          ),
        ),
        SizedBox(
          width: 38,
          child: ExcludeSemantics(
            child: AppText(
              '${settings.strength}',
              TextRole.speed,
              align: TextAlign.center,
              scaler: TextScaler.noScaling,
            ),
          ),
        ),
      ],
    );
  }
}

/// The three controls as a switch, only in landscape.
class ModeSwitch extends StatelessWidget {
  const ModeSwitch({super.key, required this.mode, required this.onPick});

  final ControlMode mode;
  final ValueChanged<ControlMode> onPick;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final colors = AppLook.of(context).colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (value, label, icon) in [
          (ControlMode.joystick, texts.modeJoystick, AppIcons.joystick),
          (ControlMode.arrows, texts.modeArrows, AppIcons.arrows),
          (ControlMode.tilt, texts.modeTilt, AppIcons.tilt),
        ])
          Tappable(
            isFlat: true,
            label: label,
            selected: value == mode,
            borderRadius: AppRadii.small,
            onTap: () => onPick(value),
            child: Surface(
              kind: SurfaceKind.segment,
              duration: AppMotion.of(context, AppMotion.quick),
              width: AppSizes.touch,
              height: AppSizes.touch,
              alignment: Alignment.center,
              color: value == mode
                  ? colors.modeOn
                  : colors.modeOn.withValues(alpha: 0),
              radius: AppRadii.small,
              child: AppIcon(
                icon,
                color: value == mode ? colors.ink : colors.paper,
              ),
            ),
          ),
      ],
    );
  }
}
