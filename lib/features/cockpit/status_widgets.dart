import 'package:flutter/widgets.dart';

import '../../core/control/link_state.dart';
import '../../core/protocol/protocol_constants.dart';
import '../../l10n/app_localizations.dart';
import '../../session/robot_session.dart';
import '../../ui/theme.dart';
import '../../ui/tokens.dart';

/// Dot and word: connected, practice or no signal.
class ConnectionLabel extends StatelessWidget {
  const ConnectionLabel({super.key, required this.session});

  final RobotSession session;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final ready = session.link.phase == LinkPhase.ready;
    final text = !ready
        ? texts.statusLost
        : session.isPractice
        ? texts.statusPractice
        : texts.statusConnected;
    return Semantics(
      liveRegion: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: ready ? AppColors.ok : AppColors.amber,
            ),
          ),
          const SizedBox(width: 9),
          Text(text, style: AppText.overlay),
        ],
      ),
    );
  }
}

/// F-16 and F-17: battery and Wi-Fi, as drawings with numbers or as words.
class TelemetryLabel extends StatelessWidget {
  const TelemetryLabel({
    super.key,
    required this.session,
    this.asWords = false,
  });

  final RobotSession session;
  final bool asWords;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: session.telemetry,
      builder: (context, _) {
        final fresh = session.link.phase == LinkPhase.ready;
        final battery = fresh ? session.control.battery : null;
        final wifi = fresh ? session.control.wifi : null;
        final batteryText = battery == null
            ? texts.unknownValue
            : texts.batteryValue(percent: battery);
        final wifiText = wifi == null
            ? texts.unknownValue
            : '$wifi/${StatusLayout.maxWifi}';
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Reading(
              label: battery == null
                  ? texts.batteryUnknown
                  : texts.batterySemantics(percent: battery),
              text: asWords ? '${texts.battery} $batteryText' : batteryText,
              drawing: asWords ? null : _BatteryPainter(battery ?? 0),
              drawingSize: const Size(28, 15),
            ),
            const SizedBox(width: 14),
            _Reading(
              label: wifi == null
                  ? texts.wifiUnknown
                  : texts.wifiSemantics(wifi: wifi),
              text: asWords ? '${texts.wifi} $wifiText' : wifiText,
              drawing: asWords ? null : _WifiPainter(wifi ?? 0),
              drawingSize: const Size(25, 15),
            ),
          ],
        );
      },
    );
  }
}

class _Reading extends StatelessWidget {
  const _Reading({
    required this.label,
    required this.text,
    required this.drawing,
    required this.drawingSize,
  });

  final String label;
  final String text;
  final CustomPainter? drawing;
  final Size drawingSize;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: label,
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (drawing != null) ...[
          CustomPaint(size: drawingSize, painter: drawing),
          const SizedBox(width: 7),
        ],
        Text(text, style: AppText.overlay),
      ],
    ),
  );
}

class _BatteryPainter extends CustomPainter {
  const _BatteryPainter(this.percent);

  final int percent;

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = AppColors.paper;
    RRect box(double x, double y, double w, double h, double r) =>
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));
    canvas
      ..drawRRect(
        box(1, 1, 23, 13, 3),
        Paint()
          ..color = AppColors.paper
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      )
      ..drawRRect(box(25.5, 4.5, 2.5, 6, 1), fill)
      ..drawRRect(box(3.5, 3.5, 18 * percent / 100, 8, 1), fill);
  }

  @override
  bool shouldRepaint(_BatteryPainter old) => old.percent != percent;
}

class _WifiPainter extends CustomPainter {
  const _WifiPainter(this.strength);

  final int strength;

  @override
  void paint(Canvas canvas, Size size) {
    const heights = [4.0, 6.0, 8.0, 10.5, 13.0, 15.0];
    for (final (index, height) in heights.indexed) {
      canvas.drawRect(
        Rect.fromLTWH(index * 4.4, size.height - height, 3, height),
        Paint()
          ..color = AppColors.paper.withValues(
            alpha: index < strength ? 1 : .35,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_WifiPainter old) => old.strength != strength;
}
