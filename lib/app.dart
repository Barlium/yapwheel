import 'package:flutter/widgets.dart';

import 'l10n/app_localizations.dart';
import 'ui/theme.dart';
import 'ui/tokens.dart';

/// Root widget. Built on plain widgets, independent of Material and Cupertino.
class YapwheelApp extends StatelessWidget {
  const YapwheelApp({super.key, this.locale});

  /// Overrides the device language.
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      color: AppColors.ink,
      debugShowCheckedModeBanner: false,
      locale: locale,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      textStyle: AppText.body,
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
          PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
      home: Builder(
        builder: (context) => ColoredBox(
          color: AppColors.ground,
          child: SafeArea(
            child: Center(
              child: Text(
                AppLocalizations.of(context).appTagline,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
