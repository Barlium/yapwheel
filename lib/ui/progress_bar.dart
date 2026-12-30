import 'package:flutter/widgets.dart';

import 'look.dart';

/// How much of something is done. The look draws it.
class ProgressBar extends StatelessWidget {
  const ProgressBar({
    super.key,
    required this.label,
    required this.value,
    required this.share,
  });

  final String label;

  /// How a screen reader says [share].
  final String value;

  /// From 0 to 1.
  final double share;

  static const _height = 18.0;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: label,
    value: value,
    child: CustomPaint(
      size: const Size(double.infinity, _height),
      painter: AppLook.of(context).progress(share.clamp(0, 1)),
    ),
  );
}
