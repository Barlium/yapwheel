import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../../session/robot_session.dart';
import '../../ui/app_buttons.dart';
import '../../ui/app_card.dart';
import '../../ui/app_icons.dart';
import '../../ui/app_page.dart';
import '../../ui/app_text.dart';
import '../../ui/look.dart';
import '../../ui/surface.dart';
import '../../ui/tokens.dart';
import 'wifi_settings.dart';

/// Leads through switching on, Wi-Fi and connecting.
class StartScreen extends StatelessWidget {
  const StartScreen({
    super.key,
    required this.session,
    required this.onOpenSettings,
    required this.onPractice,
  });

  final RobotSession session;
  final VoidCallback onOpenSettings;
  final VoidCallback onPractice;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return AppPage(
      header: _Header(onOpenSettings: onOpenSettings),
      actions: [
        AppButton(label: texts.connect, onTap: session.connect),
        AppLink(
          label: texts.tryWithoutRobot,
          isStrong: false,
          onTap: onPractice,
        ),
      ],
      children: [
        Semantics(
          header: true,
          child: AppText(texts.startTitle, TextRole.hero),
        ),
        const SizedBox.shrink(),
        _Step(
          number: 1,
          title: texts.switchStep,
          child: const Padding(
            padding: EdgeInsets.only(top: 10),
            child: _SwitchPositions(),
          ),
        ),
        _Step(
          number: 2,
          title: texts.wifiStep,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              AppText(texts.wifiStepHint, TextRole.hint),
              AppButton(
                label: texts.openWifiSettings,
                look: ButtonLook.outline,
                isSmall: true,
                onTap: () => openWifiSettings(context, session),
              ),
            ],
          ),
        ),
        _Step(
          number: 3,
          title: texts.addressStep,
          trailing: AppLink(label: texts.change, onTap: onOpenSettings),
          child: ValueListenableBuilder(
            valueListenable: session.settings,
            builder: (context, settings, _) =>
                AppText(settings.host, TextRole.hintNumber),
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 10, 0),
      child: Row(
        children: [
          Expanded(child: AppText(texts.appTitle, TextRole.brand)),
          PageHeaderButton(
            label: texts.settings,
            icon: AppIcons.sliders,
            onTap: onOpenSettings,
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.number,
    required this.title,
    required this.child,
    this.trailing,
  });

  final int number;
  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Row(
      crossAxisAlignment: trailing == null
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      spacing: 10,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(minWidth: AppLook.of(context).stepWidth),
          child: DecoratedBox(
            decoration: AppLook.of(context).stepNumber,
            child: AppText('$number', TextRole.stepNumber),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppText(title, TextRole.rowTitle),
              child,
              if (hasLargeText(context) && trailing != null)
                Align(alignment: Alignment.centerLeft, child: trailing),
            ],
          ),
        ),
        if (!hasLargeText(context)) ?trailing,
      ],
    ),
  );
}

/// Explains the switch on the robot. Nothing to tap here.
class _SwitchPositions extends StatelessWidget {
  const _SwitchPositions();

  /// From here on two tiles side by side get too narrow.
  static const _stackFromScale = 1.5;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final run = _SwitchTile(
      name: texts.switchRun,
      title: texts.switchRunTitle,
      hint: texts.switchRunHint,
      isDark: true,
    );
    final on = _SwitchTile(
      name: texts.switchOn,
      title: texts.switchOnTitle,
      hint: texts.switchOnHint,
      isDark: false,
    );
    if (MediaQuery.textScalerOf(context).scale(1) >= _stackFromScale) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [run, on],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Expanded(child: run),
          Expanded(child: on),
        ],
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.name,
    required this.title,
    required this.hint,
    required this.isDark,
  });

  final String name;
  final String title;
  final String hint;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final colors = AppLook.of(context).colors;
    final color = isDark ? colors.paper : colors.ink;
    return MergeSemantics(
      child: Surface(
        kind: SurfaceKind.plate,
        padding: const EdgeInsets.all(12),
        color: isDark ? colors.runPlate : colors.onPlate,
        radius: 13,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              name,
              TextRole.switchName,
              color: isDark ? colors.runName : color,
            ),
            const SizedBox(height: 4),
            AppText(title, TextRole.strong, color: color),
            AppText(hint, TextRole.tiny, color: color),
          ],
        ),
      ),
    );
  }
}
