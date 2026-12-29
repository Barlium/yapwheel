import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../../session/robot_session.dart';
import '../../ui/app_buttons.dart';
import '../../ui/app_card.dart';
import '../../ui/app_icons.dart';
import '../../ui/app_page.dart';
import '../../ui/tappable.dart';
import '../../ui/theme.dart';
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
          child: Text(texts.startTitle, style: AppText.hero),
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
              Text(texts.wifiStepHint, style: AppText.hint),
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
            builder: (context, settings, _) => Text(
              settings.host,
              style: AppText.hint.copyWith(fontFeatures: AppText.tabular),
            ),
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
          Expanded(child: Text(texts.appTitle, style: AppText.label)),
          Tappable(
            label: texts.settings,
            onTap: onOpenSettings,
            child: const SizedBox.square(
              dimension: AppSizes.touch,
              child: Center(child: AppIcon(AppIcons.sliders, size: 26)),
            ),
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
          constraints: const BoxConstraints(minWidth: 30),
          child: Text('$number', style: AppText.numeral),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: AppText.rowTitle),
              child,
            ],
          ),
        ),
        ?trailing,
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
    final color = isDark ? AppColors.paper : AppColors.ink;
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.ink : AppColors.quietTile,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: AppText.hero.copyWith(fontSize: 26, color: color),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: AppText.body.copyWith(
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            Text(
              hint,
              style: AppText.body.copyWith(fontSize: 14, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
