import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/control/link_state.dart';
import 'package:yapwheel/core/ports/control_transport.dart';
import 'package:yapwheel/core/ports/network_binder.dart';
import 'package:yapwheel/data/app_settings.dart';
import 'package:yapwheel/features/cockpit/cockpit_screen.dart';
import 'package:yapwheel/features/connect/connecting_screen.dart';
import 'package:yapwheel/features/connect/failure_screen.dart';
import 'package:yapwheel/features/connect/start_screen.dart';

import '../support/app_rig.dart';

const manual = AppSettings(autoConnect: false, language: LanguageChoice.de);

void main() {
  const second = Duration(seconds: 1);

  Future<AppRig> start(
    WidgetTester tester, {
    AppSettings settings = manual,
    void Function(AppRig rig)? arrange,
    bool isIos = false,
  }) async {
    final rig = AppRig(
      tester,
      settings: settings,
      asksForLocalNetwork: isIos,
      connectRetryWindow: isIos ? const Duration(seconds: 15) : Duration.zero,
    );
    arrange?.call(rig);
    await rig.showApp();
    return rig;
  }

  testWidgets('N-04, F-03 start, progress, cockpit, disconnect', (
    tester,
  ) async {
    final rig = await start(
      tester,
      arrange: (rig) => rig.robot.statusPaused = true,
    );
    expect(find.text('192.168.10.123'), findsOneWidget);
    await tester.tap(find.text('Verbinden'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.byType(ConnectingScreen), findsOneWidget);
    expect(find.text('Warte auf die erste Meldung'), findsOneWidget);
    expect(find.text('Startet'), findsOneWidget);
    expect(find.textContaining('Prüf den Schalter'), findsNothing);
    await tester.pump(const Duration(milliseconds: 5100));
    expect(find.textContaining('Prüf den Schalter'), findsOneWidget);
    rig.robot.statusPaused = false;
    await tester.pump(second);
    await tester.pump();
    expect(find.byType(CockpitScreen), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Verbindung trennen'));
    await tester.pump();
    expect(find.byType(StartScreen), findsOneWidget);
    expect(rig.robot.lastCommand!.isNeutral, isTrue);
    await rig.close();
  });

  testWidgets('F-04 the first step runs until TCP stands, cancel works', (
    tester,
  ) async {
    final rig = await start(
      tester,
      arrange: (rig) => rig.network.connectDelay = const Duration(seconds: 2),
    );
    await tester.tap(find.text('Verbinden'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Verbindung wird aufgebaut'), findsOneWidget);
    expect(find.text('Kommt danach'), findsOneWidget);
    await tester.tap(find.text('Abbrechen'));
    await tester.pump(const Duration(seconds: 3));
    expect(find.byType(StartScreen), findsOneWidget);
    expect(rig.phase, LinkPhase.disconnected);
    await rig.close();
  });

  group('failure', () {
    const titles = {
      LinkFailureKind.unreachable: 'Bist du im WLAN des Roboters?',
      LinkFailureKind.timeout: 'Bist du im WLAN des Roboters?',
      LinkFailureKind.refused: 'Ist noch ein Gerät verbunden?',
      LinkFailureKind.permission: 'Darf Yapwheel ins lokale Netzwerk?',
      LinkFailureKind.closed: 'Ist der Schalter auf 1 oder 2?',
    };
    for (final MapEntry(key: kind, value: title) in titles.entries) {
      testWidgets('N-04 ${kind.name} shows the best help first', (
        tester,
      ) async {
        final rig = await start(
          tester,
          arrange: (rig) => rig.network.connectFailure = kind,
        );
        await tester.tap(find.text('Verbinden'));
        await tester.pump(second);
        expect(find.byType(FailureScreen), findsOneWidget);
        expect(
          find.text('Unter 192.168.10.123 antwortet kein Roboter.'),
          findsOneWidget,
        );
        final all = [
          for (final text in titles.values.toSet())
            if (find.text(text).evaluate().isNotEmpty)
              (tester.getTopLeft(find.text(text)).dy, text),
        ]..sort((a, b) => a.$1.compareTo(b.$1));
        expect(all.first.$2, title);
        expect(find.textContaining('Exception'), findsNothing);

        rig.network.connectFailure = null;
        await tester.tap(find.text('Noch einmal verbinden'));
        await tester.pump(second);
        await tester.pump();
        expect(find.byType(CockpitScreen), findsOneWidget);
        await rig.close();
      });
    }

    testWidgets('no Wi-Fi at all, then back to the start', (tester) async {
      final rig = await start(
        tester,
        arrange: (rig) => rig.binder.result = BindResult.timeout,
      );
      await tester.tap(find.text('Verbinden'));
      await tester.pump();
      await tester.pump();
      expect(find.byType(FailureScreen), findsOneWidget);
      expect(rig.network.transports, isEmpty);
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.byType(StartScreen), findsOneWidget);
      await rig.close();
    });

    testWidgets('losing the Wi-Fi while driving explains itself', (
      tester,
    ) async {
      final rig = await start(tester);
      await rig.connect();
      rig.binder.loseWifi();
      await tester.pump();
      expect(find.textContaining('ist abgebrochen'), findsOneWidget);
      await rig.close();
    });
  });

  testWidgets('N-11 connects at the start, once', (tester) async {
    final rig = await start(
      tester,
      settings: const AppSettings(language: LanguageChoice.de),
    );
    await tester.pump(second);
    await tester.pump();
    expect(find.byType(CockpitScreen), findsOneWidget);
    await rig.session.disconnect();
    await tester.pump(const Duration(seconds: 5));
    expect(find.byType(StartScreen), findsOneWidget);
    expect(rig.network.transports, hasLength(1));
    await rig.close();
  });

  testWidgets('N-11 a failed automatic attempt stays quiet', (tester) async {
    final rig = await start(
      tester,
      settings: const AppSettings(language: LanguageChoice.de),
      arrange: (rig) => rig.network.connectDelay = const Duration(seconds: 9),
    );
    for (var i = 0; i < 20; i++) {
      expect(find.byType(StartScreen), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(rig.phase, LinkPhase.disconnected);
    await rig.close();
  });

  testWidgets('N-11 iOS is not asked for the network out of nowhere', (
    tester,
  ) async {
    final rig = await start(
      tester,
      settings: const AppSettings(language: LanguageChoice.de),
      isIos: true,
    );
    await tester.pump(second);
    expect(rig.network.transports, isEmpty);
    await rig.connect();
    expect(rig.store.values['hasConnected'], isTrue);
    await rig.session.disconnect();
    await rig.session.autoConnect();
    await tester.pump(second);
    expect(rig.phase, LinkPhase.ready);
    await rig.close();
  });

  testWidgets('iOS repeats for 15 s while its question is open', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final rig = await start(
      tester,
      isIos: true,
      arrange: (rig) =>
          rig.network.connectFailure = LinkFailureKind.unreachable,
    );
    await tester.tap(find.text('Verbinden'));
    await tester.pump(const Duration(seconds: 14));
    expect(find.byType(ConnectingScreen), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(FailureScreen), findsOneWidget);
    expect(find.textContaining('iPhone: Einstellungen'), findsOneWidget);
    expect(rig.network.transports.length, inInclusiveRange(14, 16));
    debugDefaultTargetPlatformOverride = null;
    await rig.close();
  });

  testWidgets('Wi-Fi settings: opened, forbidden on iOS, broken', (
    tester,
  ) async {
    final rig = await start(tester);
    final button = find.text('WLAN-Einstellungen öffnen');
    await tester.tap(button);
    await tester.pump(second);
    expect(rig.binder.settingsOpened, 1);
    expect(find.text('Verstanden'), findsNothing);

    rig.binder.canOpenSettings = false;
    for (final (platform, text) in [
      (TargetPlatform.iOS, 'WLAN antippen, CL4P-TP wählen'),
      (TargetPlatform.android, 'Öffne sie bitte von Hand'),
    ]) {
      debugDefaultTargetPlatformOverride = platform;
      await tester.tap(button);
      await tester.pump();
      await tester.pump(second);
      expect(find.textContaining(text), findsOneWidget);
      await tester.tap(find.text('Verstanden'));
      await tester.pump();
      await tester.pump(second);
      expect(find.textContaining(text), findsNothing);
    }
    debugDefaultTargetPlatformOverride = null;
    await rig.close();
  });

  group('SAFE-6', () {
    const outOfForeground = {
      AppLifecycleState.inactive: [AppLifecycleState.inactive],
      AppLifecycleState.hidden: [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
      ],
      AppLifecycleState.paused: [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ],
      AppLifecycleState.detached: [AppLifecycleState.detached],
    };
    for (final mode in ControlMode.values) {
      for (final MapEntry(key: state, value: path) in outOfForeground.entries) {
        testWidgets('${mode.name}: ${state.name} stops', (tester) async {
          final rig = await start(
            tester,
            settings: manual.copyWith(chosenMode: mode),
          );
          await rig.connect();
          await tester.pump();
          final finger = await rig.press(mode);
          expect(rig.axes, (6, 0));
          // Only the first step may be needed, whatever comes after it.
          tester.binding.handleAppLifecycleStateChanged(path.first);
          expect(rig.axes, (0, 0));
          path.skip(1).forEach(tester.binding.handleAppLifecycleStateChanged);
          await tester.pump(second);
          expect(rig.axes, (0, 0));
          if (state != AppLifecycleState.inactive) {
            expect(rig.session.camera.isOpen, isFalse);
          }
          for (final back in path.reversed.skip(1)) {
            tester.binding.handleAppLifecycleStateChanged(back);
          }
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.resumed,
          );
          await finger.moveBy(const Offset(0, -5));
          await tester.pump(second);
          expect(rig.axes, (0, 0), reason: 'SAFE-4 old finger');
          expect(rig.session.camera.isOpen, isTrue);
          await finger.up();
          await rig.close();
        });
      }
    }
  });

  testWidgets('a back gesture in the cockpit stops but stays', (tester) async {
    final rig = await start(tester);
    await rig.connect();
    await tester.pump();
    final finger = await rig.press(ControlMode.joystick);
    await tester.binding.handlePopRoute();
    expect(rig.axes, (0, 0));
    await tester.pump();
    expect(find.byType(CockpitScreen), findsOneWidget);
    await finger.up();
    await rig.close();
  });

  testWidgets('F-19 the cockpit fills the screen and keeps it awake', (
    tester,
  ) async {
    final rig = await start(tester);
    expect((rig.device.isImmersive, rig.device.awake), (false, false));
    await tester.tap(find.text('Verbinden'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(CockpitScreen), findsOneWidget);
    expect((rig.device.isImmersive, rig.device.awake), (true, true));
    await tester.tap(find.bySemanticsLabel('Verbindung trennen'));
    await tester.pump(const Duration(milliseconds: 500));
    expect((rig.device.isImmersive, rig.device.awake), (false, false));
    await rig.close();
  });

  testWidgets('the system bars are transparent with dark icons', (
    tester,
  ) async {
    final styles = <Map<Object?, Object?>>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemChrome.setSystemUIOverlayStyle') {
          styles.add(call.arguments as Map<Object?, Object?>);
        }
        return null;
      },
    );
    // Flutter remembers the style of the test before and sends only changes.
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
    await tester.pump();
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final rig = await start(tester);
    await tester.pump();
    debugDefaultTargetPlatformOverride = null;
    expect(styles.last['statusBarColor'], 0);
    expect(styles.last['systemNavigationBarColor'], 0);
    expect(styles.last['statusBarIconBrightness'], 'Brightness.dark');
    await rig.close();
  });
}
