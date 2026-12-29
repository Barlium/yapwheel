import 'package:flutter/widgets.dart';

import '../l10n/app_localizations.dart';
import 'app_buttons.dart';
import 'theme.dart';
import 'tokens.dart';

/// Short question or explanation. Completes with true when confirmed.
Future<bool> showAppDialog(
  BuildContext context, {
  required String title,
  required String text,
  String? confirm,
  bool canCancel = false,
}) async {
  final texts = AppLocalizations.of(context);
  final result = await showAppPanel<bool>(
    context,
    (context) => AppDialogFrame(
      title: title,
      actions: [
        AppButton(
          label: confirm ?? texts.ok,
          onTap: () => Navigator.of(context).pop(true),
        ),
        if (canCancel)
          AppButton(
            label: texts.cancel,
            look: ButtonLook.outline,
            onTap: () => Navigator.of(context).pop(false),
          ),
      ],
      child: Text(text),
    ),
  );
  return result ?? false;
}

/// Shows an [AppDialogFrame] above everything. Tapping beside it closes it.
Future<T?> showAppPanel<T>(BuildContext context, WidgetBuilder builder) =>
    showGeneralDialog<T>(
      context: context,
      barrierDismissible: true,
      barrierLabel: AppLocalizations.of(context).cancel,
      barrierColor: const Color(0x99000000),
      transitionDuration: AppMotion.of(context, AppMotion.quick),
      transitionBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
      pageBuilder: (context, _, _) => builder(context),
    );

class AppDialogFrame extends StatelessWidget {
  const AppDialogFrame({
    super.key,
    required this.title,
    required this.child,
    required this.actions,
  });

  final String title;
  final Widget child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => SafeArea(
    minimum: const EdgeInsets.all(16),
    child: Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Center(
        child: Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: title,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(AppRadii.card),
            ),
            child: DefaultTextStyle(
              style: AppText.body,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(title, style: AppText.title),
                    ),
                    child,
                    const SizedBox.shrink(),
                    ...actions,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
