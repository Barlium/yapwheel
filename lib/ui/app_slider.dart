import 'package:flutter/widgets.dart';

import 'look.dart';
import 'tokens.dart';

/// Slider for whole numbers.
class AppSlider extends StatelessWidget {
  const AppSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.step = 1,
    this.format,
    this.activeColor,
    this.trackColor,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final int step;
  final ValueChanged<int> onChanged;

  /// How a screen reader says a value.
  final String Function(int value)? format;

  /// From the look when missing.
  final Color? activeColor;
  final Color? trackColor;

  static const _knob = 16.0;

  void _set(int next) {
    final limited = next.clamp(min, max);
    if (limited != value) onChanged(limited);
  }

  void _follow(double x, double width) {
    final share = ((x - _knob / 2) / (width - _knob)).clamp(0.0, 1.0);
    _set(min + (share * (max - min) / step).round() * step);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppLook.of(context).colors;
    String say(int number) =>
        format?.call(number.clamp(min, max)) ?? '${number.clamp(min, max)}';
    return Semantics(
      container: true,
      slider: true,
      label: label,
      value: say(value),
      increasedValue: say(value + step),
      decreasedValue: say(value - step),
      onIncrease: () => _set(value + step),
      onDecrease: () => _set(value - step),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapDown: (details) => _follow(details.localPosition.dx, width),
            onHorizontalDragUpdate: (details) =>
                _follow(details.localPosition.dx, width),
            child: CustomPaint(
              size: Size(width, AppSizes.touch),
              painter: _SliderPainter(
                share: max == min ? 0 : (value - min) / (max - min),
                active: activeColor ?? colors.slider,
                track: trackColor ?? colors.sliderTrack,
                line: colors.sliderLine,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SliderPainter extends CustomPainter {
  const _SliderPainter({
    required this.share,
    required this.active,
    required this.track,
    required this.line,
  });

  final double share;
  final Color active;
  final Color track;

  /// Around everything.
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    const radius = AppSlider._knob / 2;
    final y = size.height / 2;
    final knob = Offset(radius + share * (size.width - 2 * radius), y);
    void bar(double end, Color color, [double extra = 0]) => canvas.drawRRect(
      RRect.fromLTRBR(
        0,
        y - 4,
        end,
        y + 4,
        const Radius.circular(4),
      ).inflate(extra),
      Paint()..color = color,
    );
    bar(size.width, line, 2.5);
    canvas.drawCircle(knob, radius + 3, Paint()..color = line);
    bar(size.width, track);
    bar(knob.dx, active);
    canvas.drawCircle(knob, radius, Paint()..color = active);
  }

  @override
  bool shouldRepaint(_SliderPainter old) =>
      old.share != share ||
      old.active != active ||
      old.track != track ||
      old.line != line;
}
