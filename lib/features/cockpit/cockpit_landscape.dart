import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/app_icons.dart';
import '../../ui/look.dart';
import '../../ui/surface.dart';
import '../../ui/tokens.dart';
import 'cockpit_notices.dart';
import 'cockpit_parts.dart';
import 'drive_pad.dart';
import 'overlay_tile.dart';
import 'speed_widgets.dart';
import 'status_widgets.dart';

/// Picture behind everything, controls in the lower corners.
class LandscapeCockpit extends StatelessWidget {
  const LandscapeCockpit(this.parts, {super.key});

  final CockpitParts parts;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.paddingOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final compact = size.width < AppSizes.compactCockpit;
        final scale = min(size.width / 844, size.height / 390).clamp(.82, 1.35);
        final side = compact ? 12.0 : 24.0;
        final padding = EdgeInsets.fromLTRB(
          max(inset.left, side),
          max(inset.top, compact ? 8 : 14),
          max(inset.right, side),
          max(inset.bottom, compact ? 10 : 22),
        );
        return Stack(
          fit: StackFit.expand,
          children: [
            parts.camera(context),
            Padding(
              padding: padding,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: _BottomRow(parts, scale: scale, compact: compact),
                  ),
                  Align(alignment: Alignment.topCenter, child: _TopBar(parts)),
                  _middle(scale),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  /// Between the corners, so the stop button always stays free.
  Widget _middle(double scale) => Padding(
    padding: EdgeInsets.only(
      top: AppSizes.touch + 8,
      left: 100 * scale + 12,
      right: 100 * scale + 12,
    ),
    child: Align(
      alignment: Alignment.topCenter,
      child: parts.isReady
          ? CockpitNotice(session: parts.session)
          : SignalLostCard(session: parts.session),
    ),
  );
}

class _TopBar extends StatelessWidget {
  const _TopBar(this.parts);

  final CockpitParts parts;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final session = parts.session;
    return Row(
      spacing: 8,
      children: [
        OverlayTile(
          label: texts.disconnect,
          icon: AppIcons.power,
          onTap: session.disconnect,
        ),
        Expanded(
          flex: 2,
          child: Align(
            alignment: Alignment.centerLeft,
            heightFactor: 1,
            child: OverlayBar(child: ConnectionLabel(session: session)),
          ),
        ),
        Expanded(
          flex: 3,
          child: Align(
            alignment: Alignment.centerRight,
            heightFactor: 1,
            child: OverlayBar(child: TelemetryLabel(session: session)),
          ),
        ),
        parts.photoTile(context),
        OverlayTile(
          label: texts.driveSettings,
          icon: AppIcons.sliders,
          onTap: parts.onOpenDriveSettings,
        ),
      ],
    );
  }
}

class _BottomRow extends StatelessWidget {
  const _BottomRow(this.parts, {required this.scale, required this.compact});

  final CockpitParts parts;
  final double scale;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final session = parts.session;
    final leftHanded = session.settings.value.leftHanded;
    final gap = compact ? 10.0 : 22.0;
    final row = [
      DrivePad(
        session: session,
        mode: parts.mode,
        size: 160 * scale,
        enabled: parts.isReady,
      ),
      SizedBox(width: gap),
      Expanded(child: _bar(context, leftHanded: leftHanded)),
      const SizedBox(width: 10),
      OverlayTile(
        label: AppLocalizations.of(context).sounds,
        icon: AppIcons.music,
        size: compact ? AppSizes.touch : AppSizes.button,
        onTap: parts.onOpenSounds,
      ),
      SizedBox(width: compact ? 8 : 12),
      parts.actions(
        width: 100 * scale,
        stopHeight: 64 * scale,
        gap: compact ? 8 : 12,
      ),
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: leftHanded ? row.reversed.toList() : row,
    );
  }

  Widget _bar(BuildContext context, {required bool leftHanded}) => Align(
    alignment: leftHanded ? Alignment.bottomRight : Alignment.bottomLeft,
    heightFactor: 1,
    child: Surface(
      kind: SurfaceKind.bar,
      constraints: const BoxConstraints(maxWidth: 384),
      padding: const EdgeInsets.all(4),
      color: AppLook.of(context).colors.bar,
      radius: AppRadii.largeButton,
      child: Row(
        children: [
          ModeSwitch(mode: parts.mode, onPick: parts.onPickMode),
          const SizedBox(width: 10),
          Expanded(
            child: SpeedControl(session: parts.session, showLabel: !compact),
          ),
        ],
      ),
    ),
  );
}
