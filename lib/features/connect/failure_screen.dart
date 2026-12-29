import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../core/ports/control_transport.dart';
import '../../l10n/app_localizations.dart';
import '../../session/robot_session.dart';
import '../../ui/app_buttons.dart';
import '../../ui/app_card.dart';
import '../../ui/app_page.dart';
import '../../ui/theme.dart';
import 'wifi_settings.dart';

/// What the user can check when there is no connection.
enum FailureHelp { wifi, robotSwitch, permission, otherDevice }

/// The most likely cause first.
List<FailureHelp> helpFor(LinkFailureKind? failure, {required bool isIos}) {
  final first = switch (failure) {
    LinkFailureKind.refused => FailureHelp.otherDevice,
    LinkFailureKind.permission => FailureHelp.permission,
    LinkFailureKind.closed => FailureHelp.robotSwitch,
    LinkFailureKind.timeout ||
    LinkFailureKind.unreachable ||
    LinkFailureKind.other ||
    null => FailureHelp.wifi,
  };
  return [
    first,
    for (final help in FailureHelp.values)
      if (help != first && (help != FailureHelp.permission || isIos)) help,
  ];
}

class FailureScreen extends StatelessWidget {
  const FailureScreen({
    super.key,
    required this.session,
    required this.onOpenDiagnostics,
  });

  final RobotSession session;
  final VoidCallback onOpenDiagnostics;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final link = session.link;
    final host = session.control.endpoint?.host ?? session.settings.value.host;
    final help = helpFor(
      link.failure,
      isIos: defaultTargetPlatform == TargetPlatform.iOS,
    );
    return AppPage(
      title: texts.failureTitle,
      onBack: session.disconnect,
      actions: [
        AppButton(
          label: texts.openWifiSettings,
          look: ButtonLook.outline,
          onTap: () => openWifiSettings(context, session),
        ),
        AppButton(label: texts.connectAgain, onTap: session.connect),
      ],
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
          child: Semantics(
            liveRegion: true,
            child: Text(
              link.wasConnected
                  ? texts.failureLost(host: host)
                  : texts.failureText(host: host),
              style: AppText.lead,
            ),
          ),
        ),
        AppCard.rows(rows: [for (final entry in help) _HelpRow(entry)]),
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: AppLink(
              label: texts.showDiagnostics,
              onTap: onOpenDiagnostics,
            ),
          ),
        ),
      ],
    );
  }
}

class _HelpRow extends StatelessWidget {
  const _HelpRow(this.help);

  final FailureHelp help;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final (title, text) = switch (help) {
      FailureHelp.wifi => (texts.helpWifi, texts.helpWifiText),
      FailureHelp.robotSwitch => (texts.helpSwitch, texts.helpSwitchText),
      FailureHelp.permission => (
        texts.helpPermission,
        texts.helpPermissionText,
      ),
      FailureHelp.otherDevice => (texts.helpOther, texts.helpOtherText),
    };
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 2,
          children: [
            Text(title, style: AppText.rowTitle),
            Text(text, style: AppText.hint),
          ],
        ),
      ),
    );
  }
}
