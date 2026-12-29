import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../../session/robot_session.dart';
import '../../ui/app_dialog.dart';

/// iOS forbids the jump into the Wi-Fi settings, so it gets a short guide.
Future<void> openWifiSettings(
  BuildContext context,
  RobotSession session,
) async {
  final opened = await session.openWifiSettings();
  if (opened || !context.mounted) return;
  final texts = AppLocalizations.of(context);
  await showAppDialog(
    context,
    title: texts.wifiGuideTitle,
    text: defaultTargetPlatform == TargetPlatform.iOS
        ? texts.wifiGuideText
        : texts.wifiSettingsFailed,
  );
}
