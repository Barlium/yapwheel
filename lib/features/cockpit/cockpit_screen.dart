import 'package:flutter/widgets.dart';

import '../../data/app_settings.dart';
import '../../session/robot_session.dart';
import '../../ui/theme.dart';
import '../../ui/tokens.dart';
import 'cockpit_keys.dart';
import 'cockpit_layout.dart';

/// Driving with the live picture.
class CockpitScreen extends StatefulWidget {
  const CockpitScreen({
    super.key,
    required this.session,
    required this.onOpenDriveSettings,
  });

  final RobotSession session;
  final VoidCallback onOpenDriveSettings;

  @override
  State<CockpitScreen> createState() => _CockpitScreenState();
}

class _CockpitScreenState extends State<CockpitScreen>
    with WidgetsBindingObserver {
  late final _keys = CockpitKeys(widget.session);
  (Size, EdgeInsets)? _screen;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.session.cockpitShown(visible: true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.session.cockpitShown(visible: false);
    super.dispose();
  }

  /// SAFE-5: rotating moves the controls under the fingers.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final screen = (
      MediaQuery.sizeOf(context),
      MediaQuery.viewPaddingOf(context),
    );
    if (_screen != null && _screen != screen) widget.session.halt();
    _screen = screen;
  }

  void _leaveFor(VoidCallback open) {
    widget.session.halt();
    open();
  }

  void _pickMode(ControlMode mode) {
    widget.session.halt();
    final settings = widget.session.settings;
    settings.update(settings.value.copyWith(chosenMode: mode));
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    return Focus(
      autofocus: true,
      onKeyEvent: (_, event) => _keys.handle(event),
      child: ColoredBox(
        color: AppColors.ink,
        child: DefaultTextStyle(
          style: AppText.overlay,
          child: ListenableBuilder(
            listenable: Listenable.merge([session, session.settings]),
            builder: (context, _) {
              final parts = CockpitParts(
                session: session,
                mode: session.settings.value.controlMode(
                  screenReader: MediaQuery.accessibleNavigationOf(context),
                ),
                onPickMode: _pickMode,
                onOpenDriveSettings: () =>
                    _leaveFor(widget.onOpenDriveSettings),
              );
              final size = MediaQuery.sizeOf(context);
              return size.width > size.height
                  ? LandscapeCockpit(parts)
                  : PortraitCockpit(parts);
            },
          ),
        ),
      ),
    );
  }
}
