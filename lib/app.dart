import 'dart:async';

import 'package:flutter/widgets.dart';

import 'composition.dart';
import 'core/control/link_state.dart';
import 'data/app_settings.dart';
import 'features/cockpit/cockpit_screen.dart';
import 'features/connect/connecting_screen.dart';
import 'features/connect/failure_screen.dart';
import 'features/connect/start_screen.dart';
import 'features/sounds/sounds_screen.dart';
import 'l10n/app_localizations.dart';
import 'ui/theme.dart';
import 'ui/tokens.dart';

/// Root widget. Built on plain widgets, independent of Material and Cupertino.
class YapwheelApp extends StatefulWidget {
  const YapwheelApp({super.key, required this.services});

  final AppServices services;

  @override
  State<YapwheelApp> createState() => _YapwheelAppState();
}

class _YapwheelAppState extends State<YapwheelApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(widget.services.session.autoConnect());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// SAFE-6
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) =>
      widget.services.session.appStateChanged(
        resumed: state == AppLifecycleState.resumed,
        hidden: switch (state) {
          AppLifecycleState.resumed || AppLifecycleState.inactive => false,
          _ => true,
        },
      );

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: widget.services.settings,
    builder: (context, settings, home) => WidgetsApp(
      color: AppColors.ink,
      debugShowCheckedModeBanner: false,
      locale: switch (settings.language) {
        LanguageChoice.system => null,
        final chosen => Locale(chosen.name),
      },
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      textStyle: AppText.body,
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
          _pageRoute<T>(builder, settings),
      home: home,
    ),
    child: _Home(widget.services),
  );
}

PageRoute<T> _pageRoute<T>(WidgetBuilder builder, [RouteSettings? settings]) =>
    PageRouteBuilder<T>(
      settings: settings,
      transitionDuration: AppMotion.normal,
      reverseTransitionDuration: AppMotion.quick,
      pageBuilder: (context, _, _) => builder(context),
      transitionsBuilder: (context, animation, _, child) =>
          MediaQuery.disableAnimationsOf(context)
          ? child
          : FadeTransition(
              opacity: animation.drive(CurveTween(curve: AppMotion.curve)),
              child: child,
            ),
    );

/// The screen follows the connection, not the other way round.
class _Home extends StatelessWidget {
  const _Home(this.services);

  final AppServices services;

  @override
  Widget build(BuildContext context) {
    final session = services.session;
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) {
        final link = session.link;
        if (link.showsCockpit) {
          return CockpitScreen(
            session: session,
            onOpenDriveSettings: () async {},
            onOpenSounds: () => _open(context, SoundsScreen(session: session)),
          );
        }
        if (link.phase == LinkPhase.failed) {
          return _backToStart(
            FailureScreen(session: session, onOpenDiagnostics: () {}),
          );
        }
        if (link.isActive && !link.isSilent) {
          return _backToStart(ConnectingScreen(session: session));
        }
        return StartScreen(
          session: session,
          onOpenSettings: () {},
          onPractice: () {},
        );
      },
    );
  }

  Future<void> _open(BuildContext context, Widget page) =>
      Navigator.of(context).push(_pageRoute((_) => page));

  Widget _backToStart(Widget screen) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (_, _) => services.session.disconnect(),
    child: screen,
  );
}
