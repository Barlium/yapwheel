import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../core/ports/permission_gate.dart';
import '../../l10n/app_localizations.dart';
import '../../session/robot_session.dart';
import '../../ui/app_icons.dart';
import '../../ui/microphone_question.dart';
import '../../ui/theme.dart';
import '../../ui/tokens.dart';

/// Starts talking, or asks for the microphone first.
Future<void> talkOrAsk(BuildContext context, RobotSession session) async {
  final audio = session.audio;
  final result = await audio.talkDown();
  if (result == PermissionResult.granted || !context.mounted) return;
  // The question covers the controls.
  session.halt();
  await askForMicrophone(
    context,
    audio.permissions,
    reason: AppLocalizations.of(context).micReasonTalk,
  );
}

/// F-14: hold to talk. The ring follows the own voice.
class TalkButton extends StatefulWidget {
  const TalkButton({
    super.key,
    required this.session,
    required this.size,
    required this.enabled,
  });

  final RobotSession session;
  final double size;
  final bool enabled;

  @override
  State<TalkButton> createState() => _TalkButtonState();
}

class _TalkButtonState extends State<TalkButton> {
  static const _smallestRing = 4.0;
  static const _ringGrowth = 10.0;

  int? _pointer;

  void _down(PointerDownEvent event) {
    if (!widget.enabled || _pointer != null) return;
    _pointer = event.pointer;
    widget.session.touched(accepted: true);
    unawaited(talkOrAsk(context, widget.session));
  }

  void _up(PointerEvent event) {
    if (event.pointer != _pointer) return;
    _pointer = null;
    widget.session.audio.talkUp();
  }

  /// A screen reader cannot hold, so a tap starts and another one ends.
  void _toggle() {
    final audio = widget.session.audio;
    audio.isTalking
        ? audio.talkUp()
        : unawaited(talkOrAsk(context, widget.session));
  }

  /// Rotating removes the button together with its finger.
  @override
  void dispose() {
    if (_pointer != null) widget.session.audio.talkUpQuietly();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final audio = widget.session.audio;
    return ListenableBuilder(
      listenable: audio,
      builder: (context, child) => Semantics(
        container: true,
        button: true,
        enabled: widget.enabled,
        label: texts.talk,
        hint: texts.talkHint,
        toggled: audio.isTalking,
        onTap: widget.enabled ? _toggle : null,
        excludeSemantics: true,
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: _down,
          onPointerUp: _up,
          onPointerCancel: _up,
          child: Opacity(
            opacity: widget.enabled ? 1 : .4,
            child: Container(
              width: widget.size,
              height: widget.size,
              padding: EdgeInsets.all(widget.size * .12),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: audio.isTalking ? AppColors.amber : AppColors.paper,
                boxShadow: [
                  if (audio.isTalking)
                    BoxShadow(
                      color: AppColors.amber.withValues(alpha: .45),
                      spreadRadius:
                          _smallestRing + _ringGrowth * audio.controller.level,
                    ),
                ],
              ),
              child: child,
            ),
          ),
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            const AppIcon(AppIcons.microphone, size: 30, color: AppColors.ink),
            Text(
              texts.talk,
              style: AppText.overlay.copyWith(
                color: AppColors.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
