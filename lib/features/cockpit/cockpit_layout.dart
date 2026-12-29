import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../core/control/link_state.dart';
import '../../data/app_settings.dart';
import '../../l10n/app_localizations.dart';
import '../../session/robot_session.dart';
import '../../ui/app_icons.dart';
import '../../ui/tokens.dart';
import 'camera_view.dart';
import 'cockpit_notices.dart';
import 'drive_pad.dart';
import 'overlay_tile.dart';
import 'speed_widgets.dart';
import 'status_widgets.dart';
import 'stop_button.dart';
import 'talk_button.dart';

/// What both cockpit layouts need.
class CockpitParts {
  const CockpitParts({
    required this.session,
    required this.mode,
    required this.onPickMode,
    required this.onOpenDriveSettings,
    required this.onOpenSounds,
  });

  final RobotSession session;
  final ControlMode mode;
  final ValueChanged<ControlMode> onPickMode;
  final VoidCallback onOpenDriveSettings;
  final VoidCallback onOpenSounds;

  bool get isReady => session.link.phase == LinkPhase.ready;

  /// Stop above talk, for the thumb that does not drive.
  Widget actions({
    required double width,
    required double stopHeight,
    required double gap,
  }) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: gap,
    children: [
      StopButton(session: session, size: Size(width, stopHeight)),
      TalkButton(session: session, size: width, enabled: isReady),
    ],
  );

  /// Off as long as there is no picture.
  Widget photoTile(BuildContext context, {Color color = AppColors.overlay}) =>
      ValueListenableBuilder(
        valueListenable: session.camera.image,
        builder: (context, image, _) => OverlayTile(
          label: AppLocalizations.of(context).takePhoto,
          icon: AppIcons.camera,
          color: color,
          onTap: image == null ? null : session.takePhoto,
        ),
      );

  Widget camera() => ListenableBuilder(
    listenable: session.telemetry,
    builder: (context, _) => CameraView(
      session: session,
      look: !isReady
          ? CameraLook.lost
          : session.camera.frozenFor != null
          ? CameraLook.frozen
          : CameraLook.live,
    ),
  );
}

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
            parts.camera(),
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
      Expanded(child: _bar(leftHanded: leftHanded)),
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

  Widget _bar({required bool leftHanded}) => Align(
    alignment: leftHanded ? Alignment.bottomRight : Alignment.bottomLeft,
    heightFactor: 1,
    child: Container(
      constraints: const BoxConstraints(maxWidth: 384),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.overlay,
        borderRadius: BorderRadius.circular(AppRadii.largeButton),
      ),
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
