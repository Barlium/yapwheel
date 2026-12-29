import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../l10n/app_localizations.dart';
import 'app_icons.dart';
import 'tappable.dart';
import 'theme.dart';
import 'tokens.dart';

/// Light page with a header, scrolling content and actions that stay visible.
/// On low screens the actions move to the right.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.children,
    this.title,
    this.header,
    this.onBack,
    this.actions = const [],
  });

  final String? title;

  /// Replaces back button and title.
  final Widget? header;
  final VoidCallback? onBack;
  final List<Widget> children;
  final List<Widget> actions;

  static const _lowScreen = 500.0;
  static const _sideWidth = 264.0;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final sideways = size.width > size.height && size.height < _lowScreen;
    final top = header ?? _PageHeader(title: title!, onBack: onBack);
    final content = SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      child: _limited(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: children,
        ),
      ),
    );
    final buttons = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: actions,
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: ColoredBox(
        color: AppColors.ground,
        child: DefaultTextStyle(
          style: AppText.body,
          child: SafeArea(
            minimum: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (sideways) top else _limited(top),
                Expanded(
                  child: sideways && actions.isNotEmpty
                      ? Row(
                          children: [
                            Expanded(child: content),
                            SizedBox(
                              width: _sideWidth,
                              child: Center(
                                child: SingleChildScrollView(
                                  padding: const EdgeInsets.only(right: 20),
                                  child: buttons,
                                ),
                              ),
                            ),
                          ],
                        )
                      : content,
                ),
                if (!sideways && actions.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                    child: _limited(buttons),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _limited(Widget child) => Center(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
      child: child,
    ),
  );
}

class _PageHeader extends StatelessWidget {
  const _PageHeader({required this.title, required this.onBack});

  final String title;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 6, 20, 0),
    child: Row(
      children: [
        Tappable(
          label: AppLocalizations.of(context).back,
          onTap: onBack ?? () => Navigator.of(context).maybePop(),
          child: const SizedBox.square(
            dimension: AppSizes.touch,
            child: Center(child: AppIcon(AppIcons.back, size: 26)),
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: AppText.title),
          ),
        ),
      ],
    ),
  );
}
