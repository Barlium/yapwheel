import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/app_icons.dart';
import '../../ui/theme.dart';
import '../../ui/tokens.dart';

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
              SizedBox.square(dimension: 32, child: _mark()),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(title, style: AppText.rowTitle),
                    Text(hint, style: AppText.hint),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mark() => switch (progress) {
    StepProgress.idle => DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.stepIdle, width: 3),
      ),
    ),
    StepProgress.busy => const _Spinner(),
    StepProgress.done => const DecoratedBox(
      decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.ink),
      child: Center(
        child: AppIcon(AppIcons.check, size: 20, color: AppColors.paper),
      ),
    ),
  };
}

class _Spinner extends StatefulWidget {
  const _Spinner();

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
    child: const CustomPaint(painter: _SpinnerPainter()),
  );
}

class _SpinnerPainter extends CustomPainter {
  const _SpinnerPainter();

  static const _quarter = 1.5707963267948966;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..color = AppColors.stepIdle;
    final circle = (Offset.zero & size).deflate(2);
    canvas
      ..drawOval(circle, paint)
      ..drawArc(
        circle,
        -_quarter * 1.5,
        _quarter,
        false,
        paint..color = AppColors.ink,
      );
  }

  @override
  bool shouldRepaint(_SpinnerPainter oldDelegate) => false;
}
