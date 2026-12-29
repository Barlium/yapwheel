import 'package:flutter/widgets.dart';

import 'app_slider.dart';
import 'theme.dart';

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
    final bold = AppText.body.copyWith(fontWeight: FontWeight.w700);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The slider itself says label and value.
        ExcludeSemantics(
          child: Row(
            spacing: 12,
            children: [
              Expanded(child: Text(label, style: bold)),
              Text(
                format(value),
                style: bold.copyWith(fontFeatures: AppText.tabular),
              ),
            ],
          ),
        ),
        if (hint case final hint?) Text(hint, style: AppText.hint),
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
