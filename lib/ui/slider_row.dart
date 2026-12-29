import 'package:flutter/widgets.dart';

import 'app_slider.dart';
import 'app_text.dart';

/// Label and value above a slider, with an optional explanation.
class SliderRow extends StatelessWidget {
  const SliderRow({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.format,
    required this.onChanged,
    this.step = 1,
    this.hint,
  });

  final String label;
  final String? hint;
  final int value;
  final int min;
  final int max;
  final int step;
  final String Function(int value) format;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The slider itself says label and value.
        ExcludeSemantics(
          // The value goes below a label that needs the whole width.
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            children: [
              AppText(label, TextRole.strong),
              AppText(format(value), TextRole.strongNumber),
            ],
          ),
        ),
        if (hint case final hint?) AppText(hint, TextRole.hint),
        AppSlider(
          label: label,
          value: value,
          min: min,
          max: max,
          step: step,
          format: format,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
