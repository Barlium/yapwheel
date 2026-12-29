import 'package:flutter/widgets.dart';

import '../l10n/app_localizations.dart';
import 'app_icons.dart';
import 'app_text.dart';
import 'look.dart';
import 'surface.dart';
import 'tappable.dart';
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
  static const _wideSideWidth = 330.0;

  @override
  Widget build(BuildContext context) {
    final look = AppLook.of(context);
    final screenPadding = MediaQuery.paddingOf(context);
    final size = MediaQuery.sizeOf(context);
    final sideways = size.width > size.height && size.height < _lowScreen;
    final top = header ?? _PageHeader(title: title!, onBack: onBack);
    final content = SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      child: RepaintBoundary(
        child: _limited(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: children,
          ),
        ),
      ),
    );
    final buttons = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: actions,
    );
    return DecoratedBox(
      decoration: look.page(isPlain: AppLook.isPlain(context)),
      child: DefaultTextStyle(
        style: AppText.styleOf(context, TextRole.body),
        child: SafeArea(
          minimum: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DecoratedBox(
                decoration: look.pageHeader(screenPadding),
                child: Padding(
                  padding: EdgeInsets.only(bottom: look.headerSpace),
                  child: sideways ? top : _limited(top),
                ),
              ),
              Expanded(
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: look.pageEdge(screenPadding),
                  child: sideways && actions.isNotEmpty
                      ? Row(
                          children: [
                            Expanded(child: content),
                            SizedBox(
                              width: hasLargeText(context) && size.width >= 800
                                  ? _wideSideWidth
                                  : _sideWidth,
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
        PageHeaderButton(
          label: AppLocalizations.of(context).back,
          icon: AppIcons.back,
          onTap: onBack ?? () => Navigator.of(context).maybePop(),
        ),
        SizedBox(width: AppLook.of(context).headerGap),
        Expanded(
          child: Semantics(header: true, child: AppText(title, TextRole.title)),
        ),
      ],
    ),
  );
}

/// Icon button in the header of a page.
class PageHeaderButton extends StatelessWidget {
  const PageHeaderButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppLook.of(context).colors;
    return Tappable(
      label: label,
      onTap: onTap,
      child: Surface(
        kind: SurfaceKind.header,
        color: colors.headerButton,
        width: AppSizes.touch,
        height: AppSizes.touch,
        alignment: Alignment.center,
        child: AppIcon(icon, size: 26, color: colors.onHeaderButton),
      ),
    );
  }
}
