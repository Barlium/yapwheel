import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/app_icons.dart';
import '../../ui/look.dart';
import '../../ui/palette.dart';
import '../../ui/surface.dart';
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
        final colors = AppLook.of(context).colors;
        final size = constraints.biggest;
        final scale = min(size.width / 390, size.height / 760).clamp(.82, 1.5);
        return Column(
          children: [
            _statusRow(),
            Expanded(child: _picture(context)),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 10 * scale,
              ),
              child: Surface(
                kind: SurfaceKind.bar,
                color: colors.speedBar,
                padding: const EdgeInsets.only(left: 10, right: 2),
                child: SpeedControl(session: parts.session),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _controls(colors, size, scale),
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

  Widget _picture(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      parts.camera(context),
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

  Widget _controls(AppPalette colors, Size size, double scale) {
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
        color: colors.panelSolid,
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
    final color = AppLook.of(context).colors.tileSolid;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        OverlayTile(
          label: texts.disconnect,
          icon: AppIcons.power,
          color: color,
          onTap: parts.session.disconnect,
        ),
        OverlayTile(
          label: texts.sounds,
          icon: AppIcons.music,
          color: color,
          onTap: parts.onOpenSounds,
        ),
        parts.photoTile(context, color: color),
        OverlayTile(
          label: texts.driveSettings,
          icon: AppIcons.sliders,
          color: color,
          onTap: parts.onOpenDriveSettings,
        ),
      ],
    );
  }
}
