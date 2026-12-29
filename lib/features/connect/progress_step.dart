import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/app_icons.dart';
import '../../ui/app_text.dart';
import '../../ui/look.dart';
import '../../ui/palette.dart';

enum StepProgress { idle, busy, done }

class ProgressStep extends StatelessWidget {
  const ProgressStep({
    super.key,
    required this.title,
    required this.hint,
    required this.progress,
  });

  final String title;
  final String hint;
  final StepProgress progress;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return MergeSemantics(
      child: Semantics(
        value: switch (progress) {
          StepProgress.idle => texts.stepIdleLabel,
          StepProgress.busy => texts.stepBusyLabel,
          StepProgress.done => texts.stepDoneLabel,
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            spacing: 14,
            children: [
              SizedBox.square(
                dimension: 32,
                child: _mark(AppLook.of(context).colors),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppText(title, TextRole.rowTitle),
                    AppText(hint, TextRole.hint),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mark(AppPalette colors) => switch (progress) {
    StepProgress.idle => DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: colors.stepIdle, width: 3),
      ),
    ),
    StepProgress.busy => _Spinner(colors),
    StepProgress.done => DecoratedBox(
      decoration: BoxDecoration(shape: BoxShape.circle, color: colors.ink),
      child: Center(
        child: AppIcon(AppIcons.check, size: 20, color: colors.paper),
      ),
    ),
  };
}

class _Spinner extends StatefulWidget {
  const _Spinner(this.colors);

  final AppPalette colors;

  @override
  State<_Spinner> createState() => _SpinnerState();
}

class _SpinnerState extends State<_Spinner>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  /// Stands still with reduced motion. The hint says that it is running.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _turn.stop();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(
    turns: _turn,
    child: CustomPaint(painter: _SpinnerPainter(widget.colors)),
  );
}

class _SpinnerPainter extends CustomPainter {
  const _SpinnerPainter(this.colors);

  final AppPalette colors;

  static const _quarter = 1.5707963267948966;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..color = colors.stepIdle;
    final circle = (Offset.zero & size).deflate(2);
    canvas
      ..drawOval(circle, paint)
      ..drawArc(
        circle,
        -_quarter * 1.5,
        _quarter,
        false,
        paint..color = colors.ink,
      );
  }

  @override
  bool shouldRepaint(_SpinnerPainter old) => old.colors != colors;
}
