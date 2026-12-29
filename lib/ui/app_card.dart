import 'package:flutter/widgets.dart';

import 'tokens.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  }) : color = AppColors.card;

  /// Something the user should read now.
  const AppCard.notice({super.key, required this.child})
    : padding = const EdgeInsets.all(16),
      color = AppColors.amber;

  /// Rows with lines between them.
  AppCard.rows({super.key, required List<Widget> rows})
    : padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
      color = AppColors.card,
      child = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, row) in rows.indexed) ...[
            if (index > 0)
              const SizedBox(
                height: 1,
                child: ColoredBox(color: AppColors.line),
              ),
            row,
          ],
        ],
      );

  final Widget child;
  final EdgeInsets padding;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(AppRadii.card),
    ),
    child: child,
  );
}
