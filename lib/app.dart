import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'composition.dart';
import 'core/control/link_state.dart';
import 'data/app_settings.dart';
import 'features/cockpit/cockpit_screen.dart';
import 'features/connect/connecting_screen.dart';
import 'features/connect/failure_screen.dart';
import 'features/connect/start_screen.dart';
import 'features/diagnostics/diagnostics_screen.dart';
import 'features/drive_settings/drive_settings_screen.dart';
import 'features/settings/legal_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/sounds/sounds_screen.dart';
import 'l10n/app_localizations.dart';
import 'ui/app_dialog.dart';
import 'ui/app_text.dart';
import 'ui/look.dart';
import 'ui/tokens.dart';

const _transparent = Color(0x00000000);
const _systemBars = SystemUiOverlayStyle(
  statusBarColor: _transparent,
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemNavigationBarColor: _transparent,
  systemNavigationBarIconBrightness: Brightness.dark,
  systemNavigationBarContrastEnforced: false,
);

AppLook lookOf(LookChoice choice) => switch (choice) {
  LookChoice.clear => AppLook.clear,
  LookChoice.comic => AppLook.comic,
};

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
    builder: (context, settings, home) => LookScope(
      look: lookOf(settings.look),
      child: Builder(builder: (context) => _app(context, settings, home!)),
    ),
    child: _Home(widget.services),
  );

  Widget _app(BuildContext context, AppSettings settings, Widget home) =>
      WidgetsApp(
        color: AppLook.of(context).colors.ink,
        debugShowCheckedModeBanner: false,
        // Dark icons, because all pages with visible system bars are light.
        builder: (context, child) =>
            AnnotatedRegion(value: _systemBars, child: child!),
        locale: switch (settings.language) {
          LanguageChoice.system => null,
          final chosen => Locale(chosen.name),
        },
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        textStyle: AppText.styleOf(context, TextRole.body),
        pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
            _pageRoute<T>(builder, settings),
        home: home,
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
    final pages = _Pages(services, Navigator.of(context));
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) {
        final link = session.link;
        if (link.showsCockpit) {
          return CockpitScreen(
            session: session,
            onOpenDriveSettings: pages.driveSettings,
            onOpenSounds: pages.sounds,
          );
        }
        if (link.phase == LinkPhase.failed) {
          return _backToStart(
            FailureScreen(
              session: session,
              onOpenDiagnostics: pages.diagnostics,
            ),
          );
        }
        if (link.isActive && !link.isSilent) {
          return _backToStart(ConnectingScreen(session: session));
        }
        return StartScreen(
          session: session,
          onOpenSettings: pages.settings,
          onPractice: pages.practice,
        );
      },
    );
  }

  Widget _backToStart(Widget screen) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (_, _) => services.session.disconnect(),
    child: screen,
  );
}

/// Opens the pages above the home screen. The features do not know each other.
class _Pages {
  const _Pages(this._services, this._navigator);

  final AppServices _services;
  final NavigatorState _navigator;

  Future<void> _open(Widget page) =>
      _navigator.push(_pageRoute<void>((_) => page));

  Future<void> driveSettings() =>
      _open(DriveSettingsScreen(settings: _services.settings));

  Future<void> sounds() => _open(SoundsScreen(session: _services.session));

  Future<void> diagnostics() => _open(
    DiagnosticsScreen(session: _services.session, share: _services.share),
  );

  Future<void> settings() => _open(
    SettingsScreen(
      session: _services.session,
      urls: _services.urls,
      repository: _services.repository,
      onOpen: _open,
      onPractice: practice,
      onOpenDiagnostics: diagnostics,
      onOpenLegal: () => _open(LegalScreen(onOpen: _open)),
    ),
  );

  Future<void> practice() async {
    _navigator.popUntil((route) => route.isFirst);
    if (await _services.session.startPractice()) return;
    final context = _navigator.context;
    if (!context.mounted) return;
    final texts = AppLocalizations.of(context);
    await showAppDialog(
      context,
      title: texts.practiceMode,
      text: texts.practiceFailed,
    );
  }
}
