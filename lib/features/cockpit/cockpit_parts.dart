import 'package:flutter/widgets.dart';

import '../../core/control/link_state.dart';
import '../../data/app_settings.dart';
import '../../l10n/app_localizations.dart';
import '../../session/robot_session.dart';
import '../../ui/app_icons.dart';
import '../../ui/look.dart';
import 'camera_view.dart';
import 'overlay_tile.dart';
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
      TalkButton(session: session, size: width, room: gap, enabled: isReady),
    ],
  );

  /// Off as long as there is no picture.
  Widget photoTile(BuildContext context, {Color? color}) =>
      ValueListenableBuilder(
        valueListenable: session.camera.image,
        builder: (context, image, _) => OverlayTile(
          label: AppLocalizations.of(context).takePhoto,
          icon: AppIcons.camera,
          color: color,
          onTap: image == null ? null : session.takePhoto,
        ),
      );

  Widget camera(BuildContext context) => DecoratedBox(
    position: DecorationPosition.foreground,
    decoration: AppLook.of(context).pictureFrame,
    child: ListenableBuilder(
      listenable: session.telemetry,
      builder: (context, _) => CameraView(
        session: session,
        look: !isReady
            ? CameraLook.lost
            : session.camera.frozenFor != null
            ? CameraLook.frozen
            : CameraLook.live,
      ),
    ),
  );
}
