import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/app_icons.dart';
import '../../ui/tokens.dart';
import 'cockpit_notices.dart';
import 'cockpit_parts.dart';
import 'drive_pad.dart';
import 'overlay_tile.dart';
import 'speed_widgets.dart';
import 'status_widgets.dart';

/// Picture on top, controls below it.
class PortraitCockpit extends StatelessWidget {
  const PortraitCockpit(this.parts, {super.key});

  final CockpitParts parts;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final scale = min(size.width / 390, size.height / 760).clamp(.82, 1.5);
        return Column(
          children: [
            _statusRow(),
            Expanded(child: _picture()),
            Padding(
              padding: EdgeInsets.fromLTRB(20, 10 * scale, 12, 10 * scale),
              child: SpeedControl(session: parts.session),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _controls(size, scale),
            ),
            SizedBox(height: 18 * scale),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: _tiles(context),
            ),
          ],
        );
      },
    ),
  );

  Widget _statusRow() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: SizedBox(
      height: AppSizes.touch,
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: ConnectionLabel(session: parts.session),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: TelemetryLabel(session: parts.session, asWords: true),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _picture() => Stack(
    fit: StackFit.expand,
    children: [
      parts.camera(),
      Padding(
        padding: const EdgeInsets.all(12),
        child: Align(
          alignment: parts.isReady ? Alignment.topCenter : Alignment.center,
          child: parts.isReady
              ? CockpitNotice(session: parts.session)
              : SignalLostCard(session: parts.session),
        ),
      ),
    ],
  );

  Widget _controls(Size size, double scale) {
    final session = parts.session;
    final actionWidth = 116 * scale;
    final free = size.width - 40 - 12 - actionWidth;
    final pad = min(208 * scale, free);
    final row = [
      DrivePad(
        session: session,
        mode: parts.mode,
        size: pad,
        enabled: parts.isReady,
        color: AppColors.panelSolid,
      ),
      const Spacer(),
      parts.actions(
        width: actionWidth,
        stopHeight: 80 * scale,
        gap: 12 * scale,
      ),
    ];
    return Row(
      children: session.settings.value.leftHanded ? row.reversed.toList() : row,
    );
  }

  Widget _tiles(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        OverlayTile(
          label: texts.disconnect,
          icon: AppIcons.power,
          color: AppColors.panelSolid,
          onTap: parts.session.disconnect,
        ),
        OverlayTile(
          label: texts.sounds,
          icon: AppIcons.music,
          color: AppColors.panelSolid,
          onTap: parts.onOpenSounds,
        ),
        parts.photoTile(context, color: AppColors.panelSolid),
        OverlayTile(
          label: texts.driveSettings,
          icon: AppIcons.sliders,
          color: AppColors.panelSolid,
          onTap: parts.onOpenDriveSettings,
        ),
      ],
    );
  }
}
