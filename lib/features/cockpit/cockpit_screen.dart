import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../data/app_settings.dart';
import '../../session/robot_session.dart';
import '../../ui/app_text.dart';
import '../../ui/look.dart';
import 'cockpit_keys.dart';
import 'cockpit_landscape.dart';
import 'cockpit_parts.dart';
import 'cockpit_portrait.dart';
import 'talk_button.dart';

/// Driving with the live picture.
class CockpitScreen extends StatefulWidget {
  const CockpitScreen({
    super.key,
    required this.session,
    required this.onOpenDriveSettings,
    required this.onOpenSounds,
  });

  final RobotSession session;

  /// Completes when the user is back.
  final Future<void> Function() onOpenDriveSettings;
  final Future<void> Function() onOpenSounds;

  @override
  State<CockpitScreen> createState() => _CockpitScreenState();
}

class _CockpitScreenState extends State<CockpitScreen>
    with WidgetsBindingObserver {
  late final _keys = CockpitKeys(
    widget.session,
    onTalk: () => unawaited(talkOrAsk(context, widget.session)),
  );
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

  /// The cockpit stays alive below the other page, but nobody drives there.
  Future<void> _leaveFor(Future<void> Function() open) async {
    widget.session
      ..halt()
      ..cockpitShown(visible: false);
    await open();
    if (mounted) widget.session.cockpitShown(visible: true);
  }

  void _pickMode(ControlMode mode) {
    widget.session.halt();
    final settings = widget.session.settings;
    settings.update(settings.value.copyWith(chosenMode: mode));
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    return PopScope(
      // An accidental back gesture at the edge must not disconnect.
      canPop: false,
      onPopInvokedWithResult: (_, _) => session.halt(),
      child: _controls(session),
    );
  }

  Widget _controls(RobotSession session) {
    return Focus(
      autofocus: true,
      onKeyEvent: (_, event) => _keys.handle(event),
      child: DecoratedBox(
        decoration: AppLook.of(context)
            .cockpit(isPlain: AppLook.isPlain(context)),
        child: DefaultTextStyle(
          style: AppText.styleOf(context, TextRole.overlay),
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
                onOpenSounds: () => _leaveFor(widget.onOpenSounds),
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
