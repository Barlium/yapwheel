import 'package:flutter/widgets.dart';

import 'look.dart';
import 'surface.dart';
import 'tokens.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  }) : _kind = SurfaceKind.card;

  /// Something the user should read now.
  const AppCard.notice({super.key, required this.child})
    : padding = const EdgeInsets.all(16),
      _kind = SurfaceKind.notice;

  /// Rows with lines between them.
  AppCard.rows({super.key, required List<Widget> rows})
    : padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
      _kind = SurfaceKind.card,
      child = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, row) in rows.indexed) ...[
            if (index > 0) const RowLine(),
            row,
          ],
        ],
      );

  final Widget child;
  final EdgeInsets padding;
  final SurfaceKind _kind;

  @override
  Widget build(BuildContext context) {
    final colors = AppLook.of(context).colors;
    return Surface(
      kind: _kind,
      color: _kind == SurfaceKind.notice ? colors.amber : colors.card,
      radius: AppRadii.card,
      padding: padding,
      child: child,
    );
  }
}

/// Between two rows of a card. Always one high, so all looks fit the same.
class RowLine extends StatelessWidget {
  const RowLine({super.key});

  @override
  Widget build(BuildContext context) {
    final look = AppLook.of(context);
    return SizedBox(
      height: 1,
      child: OverflowBox(
        maxHeight: look.lineWidth,
        child: SizedBox(
          height: look.lineWidth,
          width: double.infinity,
          child: ColoredBox(color: look.colors.line),
        ),
      ),
    );
  }
}
