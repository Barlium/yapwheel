import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../config/app_version.dart';
import '../../core/audio/audio_controller.dart';
import '../../core/control/link_state.dart';
import '../../core/ports/gateways.dart';
import '../../l10n/app_localizations.dart';
import '../../session/diagnostics.dart';
import '../../session/robot_session.dart';
import '../../ui/app_buttons.dart';
import '../../ui/app_card.dart';
import '../../ui/app_dialog.dart';
import '../../ui/app_page.dart';
import '../../ui/theme.dart';
import 'packet_card.dart';

/// N-10: what really happens on the wire.
class DiagnosticsScreen extends StatelessWidget {
  const DiagnosticsScreen({
    super.key,
    required this.session,
    required this.share,
  });

  final RobotSession session;
  final ShareGateway share;

  Future<void> _share(BuildContext context) async {
    final texts = AppLocalizations.of(context);
    final report = Diagnostics.of(session)
        .report(version: appVersion, platform: defaultTargetPlatform.name);
    final shared = await share.shareText(report, subject: 'Yapwheel');
    if (shared || !context.mounted) return;
    await showAppDialog(
      context,
      title: texts.diagnostics,
      text: texts.diagShareFailed,
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([session, session.telemetry, session.audio]),
    builder: (context, _) {
      final texts = AppLocalizations.of(context);
      final now = Diagnostics.of(session);
      return AppPage(
        title: texts.diagnostics,
        actions: [
          AppButton(
            label: texts.diagShare,
            look: ButtonLook.dark,
            onTap: () => _share(context),
          ),
        ],
        children: [
          AppCard.rows(rows: _channels(now, texts)),
          PacketCard(
            title: texts.diagLastStatus,
            bytes: now.status?.bytes,
            meaning: _statusMeaning(now, texts),
          ),
          PacketCard(
            title: texts.diagLastSent,
            bytes: now.lastSent,
            meaning: switch (now.lastAxes) {
              null => null,
              (0, 0) => texts.diagStandstill,
              (final throttle, final steering) => texts.diagAxes(
                throttle: throttle,
                steering: steering,
              ),
            },
          ),
          if (now.messages.isNotEmpty)
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  Text(texts.diagMessages, style: AppText.label),
                  for (final message in now.messages)
                    Text(message, style: AppText.mono.copyWith(fontSize: 13)),
                ],
              ),
            ),
        ],
      );
    },
  );

  List<Widget> _channels(Diagnostics now, AppLocalizations texts) {
    final age = now.statusAge;
    final seconds = NumberFormat('0.0', texts.localeName);
    return [
      _ChannelRow(
        name: texts.stepControl,
        hint: texts.diagTcp(port: now.endpoint.controlPort),
        value: now.isConnected
            ? texts.statusConnected
            : now.phase == LinkPhase.connecting
            ? texts.diagConnecting
            : texts.diagDisconnected,
      ),
      _ChannelRow(
        name: texts.diagStatus,
        hint: age == null
            ? texts.diagStatusNever
            : texts.diagStatusAge(
                age: seconds.format(age.inMilliseconds / 1000),
              ),
        value: age == null
            ? texts.diagNone
            : now.isStatusFresh
            ? texts.diagFresh
            : texts.diagStale,
      ),
      _ChannelRow(
        name: texts.stepCamera,
        hint: texts.diagHttp(port: now.endpoint.cameraPort),
        value: now.isCameraOpen
            ? texts.diagFps(fps: now.framesPerSecond)
            : texts.diagNone,
      ),
      _ChannelRow(
        name: texts.talk,
        hint: texts.diagUdp(port: now.endpoint.audioPort),
        value: now.activity != AudioActivity.idle
            ? texts.diagTalking
            : now.isStatusFresh
            ? texts.diagReady
            : texts.diagNone,
      ),
    ];
  }

  String? _statusMeaning(Diagnostics now, AppLocalizations texts) {
    final status = now.status;
    if (status == null) return null;
    return status.hasValidBattery && status.hasValidWifi
        ? texts.diagStatusDecoded(battery: status.battery, wifi: status.wifi)
        : texts.diagStatusOdd(battery: status.battery, wifi: status.wifi);
  }
}

class _ChannelRow extends StatelessWidget {
  const _ChannelRow({
    required this.name,
    required this.hint,
    required this.value,
  });

  final String name;
  final String hint;
  final String value;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        spacing: 10,
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(name, style: AppText.label),
                Text(
                  hint,
                  style: AppText.hint.copyWith(fontFeatures: AppText.tabular),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppText.body.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: AppText.tabular,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
