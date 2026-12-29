import 'package:flutter/widgets.dart';

import '../core/ports/permission_gate.dart';
import '../l10n/app_localizations.dart';
import 'app_dialog.dart';

/// Explains why the microphone is needed, then lets the system ask. Completes
/// with true when it may be used now.
Future<bool> askForMicrophone(
  BuildContext context,
  PermissionGate gate, {
  required String reason,
}) async {
  final texts = AppLocalizations.of(context);
  var result = await gate.microphone();
  if (result == PermissionResult.granted) return true;
  if (!context.mounted) return false;
  if (result == PermissionResult.denied) {
    final wanted = await showAppDialog(
      context,
      title: texts.micReasonTitle,
      text: reason,
      confirm: texts.continueLabel,
      canCancel: true,
    );
    if (!wanted) return false;
    result = await gate.requestMicrophone();
  }
  if (result == PermissionResult.blocked && context.mounted) {
    final open = await showAppDialog(
      context,
      title: texts.micReasonTitle,
      text: texts.micBlocked,
      confirm: texts.openAppSettings,
      canCancel: true,
    );
    if (open) await gate.openAppSettings();
  }
  return result == PermissionResult.granted;
}
