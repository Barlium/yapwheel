import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../../session/robot_session.dart';
import '../../ui/theme.dart';
import '../../ui/tokens.dart';

/// SAFE-7. Works on touch down, not on release, and is never disabled.
class StopButton extends StatefulWidget {
  const StopButton({super.key, required this.session, required this.size});

  final RobotSession session;
  final Size size;

  @override
  State<StopButton> createState() => _StopButtonState();
}

class _StopButtonState extends State<StopButton> {
  bool _pressed = false;

  void _press(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      label: AppLocalizations.of(context).stop,
      onTap: widget.session.stopAll,
      excludeSemantics: true,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) {
          widget.session.stopAll();
          _press(true);
        },
        onPointerUp: (_) => _press(false),
        onPointerCancel: (_) => _press(false),
        child: Container(
          width: widget.size.width,
          height: widget.size.height,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: AppColors.stop,
            borderRadius: BorderRadius.circular(AppRadii.largeButton),
            border: _pressed
                ? Border.all(color: AppColors.onStop, width: 3)
                : null,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(AppLocalizations.of(context).stop, style: AppText.stop),
          ),
        ),
      ),
    );
  }
}
