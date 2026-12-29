import 'package:flutter/widgets.dart';

import '../../core/protocol/protocol_constants.dart';
import '../../data/app_settings.dart';
import '../../data/settings_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_card.dart';
import '../../ui/app_page.dart';
import '../../ui/app_rows.dart';
import '../../ui/app_text.dart';
import '../../ui/slider_row.dart';

/// Driving and talking.
class DriveSettingsScreen extends StatelessWidget {
  const DriveSettingsScreen({super.key, required this.settings});

  final SettingsRepository settings;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return ValueListenableBuilder(
      valueListenable: settings,
      builder: (context, values, _) => AppPage(
        title: texts.driveSettingsTitle,
        children: [
          _mode(context, values, texts),
          AppCard.rows(
            rows: [
              _padded(
                SliderRow(
                  label: texts.speed,
                  value: values.strength,
                  min: 1,
                  max: ControlLayout.maxAxis,
                  format: (value) =>
                      texts.speedOf(value: value, max: values.strengthLimit),
                  onChanged: (value) =>
                      settings.update(values.copyWith(strength: value)),
                ),
              ),
              _padded(
                SliderRow(
                  label: texts.speedLimit,
                  hint: texts.speedLimitHint,
                  value: values.strengthLimit,
                  min: 1,
                  max: ControlLayout.maxAxis,
                  format: (value) => '$value',
                  onChanged: (value) =>
                      settings.update(values.copyWith(strengthLimit: value)),
                ),
              ),
            ],
          ),
          AppCard(
            child: SliderRow(
              label: texts.talkLevel,
              hint: texts.talkLevelHint,
              value: values.talkLevel,
              min: 10,
              max: 100,
              step: 10,
              format: (percent) => texts.percentValue(percent: percent),
              onChanged: (value) =>
                  settings.update(values.copyWith(talkLevel: value)),
            ),
          ),
          _switches(values, texts),
        ],
      ),
    );
  }

  Widget _padded(Widget child) =>
      Padding(padding: const EdgeInsets.only(top: 10, bottom: 4), child: child);

  Widget _mode(
    BuildContext context,
    AppSettings values,
    AppLocalizations texts,
  ) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        AppText(texts.controlMode, TextRole.label),
        ChoiceBar(
          values: ControlMode.values,
          selected: values.controlMode(
            screenReader: MediaQuery.accessibleNavigationOf(context),
          ),
          nameOf: (mode) => switch (mode) {
            ControlMode.joystick => texts.modeJoystick,
            ControlMode.arrows => texts.modeArrows,
            ControlMode.tilt => texts.modeTilt,
          },
          onPick: (mode) => settings.update(values.copyWith(chosenMode: mode)),
        ),
      ],
    ),
  );

  Widget _switches(AppSettings values, AppLocalizations texts) => AppCard.rows(
    rows: [
      SwitchRow(
        label: texts.leftHanded,
        hint: texts.leftHandedHint,
        value: values.leftHanded,
        onChanged: (on) => settings.update(values.copyWith(leftHanded: on)),
      ),
      SwitchRow(
        label: texts.haptics,
        hint: texts.hapticsHint,
        value: values.haptics,
        onChanged: (on) => settings.update(values.copyWith(haptics: on)),
      ),
      SwitchRow(
        label: texts.invertThrottle,
        hint: texts.invertThrottleHint,
        value: values.invertThrottle,
        onChanged: (on) => settings.update(values.copyWith(invertThrottle: on)),
      ),
      SwitchRow(
        label: texts.invertSteering,
        hint: texts.invertSteeringHint,
        value: values.invertSteering,
        onChanged: (on) => settings.update(values.copyWith(invertSteering: on)),
      ),
    ],
  );
}
