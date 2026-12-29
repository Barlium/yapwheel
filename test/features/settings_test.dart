import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/config/app_links.dart';
import 'package:yapwheel/config/app_version.dart';
import 'package:yapwheel/core/control/link_state.dart';
import 'package:yapwheel/core/input/drive_input.dart';
import 'package:yapwheel/data/app_settings.dart';
import 'package:yapwheel/features/cockpit/cockpit_screen.dart';
import 'package:yapwheel/features/connect/start_screen.dart';
import 'package:yapwheel/features/diagnostics/diagnostics_screen.dart';
import 'package:yapwheel/features/drive_settings/drive_settings_screen.dart';
import 'package:yapwheel/features/settings/language_screen.dart';
import 'package:yapwheel/features/settings/legal_screen.dart';
import 'package:yapwheel/features/settings/settings_screen.dart';
import 'package:yapwheel/session/diagnostics.dart';

import '../support/app_rig.dart';

const manual = AppSettings(autoConnect: false, language: LanguageChoice.de);
final repository = Uri.parse('https://example.com/yapwheel');
const portrait = Size(390, 844);

void main() {
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Widget settingsScreen(AppRig rig) => SettingsScreen(
    session: rig.session,
    urls: rig.gateways,
    repository: rig.services.repository,
    onOpen: (_) {},
    onPractice: () {},
    onOpenDiagnostics: () {},
    onOpenLegal: () {},
  );

  group('settings', () {
    testWidgets('F-01, F-02 the address is checked and saved', (tester) async {
      final rig = AppRig(tester, settings: manual);
      await rig.show(settingsScreen(rig), size: portrait);
      final field = find.byType(EditableText);
      for (final (input, error) in [
        ('', 'Gib eine Adresse ein.'),
        ('a:80', 'ohne Port'),
        ('http://a', 'ohne Port'),
        ('a b', 'ohne Port'),
      ]) {
        await tester.enterText(field, input);
        await tester.pump();
        expect(find.textContaining(error), findsOneWidget, reason: input);
        expect(rig.settings.value.host, '192.168.10.123', reason: input);
      }
      await tester.enterText(field, 'robot.example ');
      await tester.pump();
      expect(rig.settings.value.host, 'robot.example');
      expect(rig.store.values['host'], 'robot.example');
      expect(find.textContaining('ohne Port'), findsNothing);
      await rig.close();
    });

    testWidgets('F-01 the address is locked while connected', (tester) async {
      final rig = AppRig(tester);
      await rig.connect();
      await rig.show(settingsScreen(rig), size: portrait);
      expect(find.textContaining('erst die Verbindung trennen'), findsOne);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).readOnly,
        isTrue,
      );
      await rig.close();
    });

    testWidgets('F-20 both switches are saved', (tester) async {
      final rig = AppRig(tester, settings: manual);
      await rig.show(settingsScreen(rig), size: portrait);
      final before = rig.settings.value;
      await tap(tester, find.text('Automatisch verbinden'));
      await tap(tester, find.text('Bild füllt den Bildschirm'));
      expect(rig.store.values['autoConnect'], !before.autoConnect);
      expect(rig.store.values['fillScreen'], !before.fillScreen);
      await rig.close();
    });

    testWidgets('names nobody else and says so', (tester) async {
      final rig = AppRig(tester, settings: manual);
      await rig.show(settingsScreen(rig), size: portrait);
      expect(
        find.text('Inoffizielle App. Kein Produkt von Gearbox oder 2K.'),
        findsOneWidget,
      );
      await rig.close();
    });
  });

  group('N-13 source code', () {
    test('only https addresses with a host count', () {
      expect(AppLinks.parseHttps('https://example.com/a'), isNotNull);
      for (final bad in [
        '',
        ' ',
        'http://example.com',
        'https://',
        'x',
        '::',
      ]) {
        expect(AppLinks.parseHttps(bad), isNull, reason: bad);
      }
    });

    testWidgets('without an address the card is gone', (tester) async {
      final rig = AppRig(tester, settings: manual);
      await rig.show(settingsScreen(rig), size: portrait);
      expect(find.text('Kostenlos und quelloffen'), findsNothing);
      expect(find.text('Quellcode'), findsNothing);
      await rig.close();
    });

    testWidgets('opens the browser at once without the robot', (tester) async {
      final rig = AppRig(tester, settings: manual, repository: repository);
      await rig.show(settingsScreen(rig), size: portrait);
      await tap(tester, find.text('Quellcode'));
      expect(rig.gateways.opened, [repository]);
      await rig.close();
    });

    testWidgets('warns in the Wi-Fi of the robot', (tester) async {
      final rig = AppRig(tester, repository: repository);
      await rig.connect();
      await rig.show(settingsScreen(rig), size: portrait);
      await tap(tester, find.text('Quellcode'));
      expect(rig.gateways.opened, isEmpty);
      await tap(tester, find.text('Abbrechen'));
      expect(rig.gateways.opened, isEmpty);
      await tap(tester, find.text('Quellcode'));
      await tap(tester, find.text('Trotzdem öffnen'));
      expect(rig.gateways.opened, [repository]);
      await rig.close();
    });

    testWidgets('offers the address when no browser opens', (tester) async {
      final rig = AppRig(tester, settings: manual, repository: repository);
      rig.gateways.works = false;
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      await rig.show(settingsScreen(rig), size: portrait);
      await tap(tester, find.text('Quellcode'));
      expect(find.textContaining('$repository'), findsOneWidget);
      await tap(tester, find.text('Adresse kopieren'));
      expect(copied, '$repository');
      await rig.close();
    });
  });

  group('drive settings', () {
    Future<AppRig> open(WidgetTester tester) async {
      final rig = AppRig(tester, settings: manual);
      await rig.show(
        DriveSettingsScreen(settings: rig.settings),
        size: portrait,
      );
      return rig;
    }

    testWidgets('picks the control mode', (tester) async {
      final rig = await open(tester);
      for (final (name, mode) in [
        ('Pfeile', ControlMode.arrows),
        ('Neigung', ControlMode.tilt),
        ('Joystick', ControlMode.joystick),
      ]) {
        await tap(tester, find.text(name));
        expect(rig.settings.value.chosenMode, mode);
      }
      await rig.close();
    });

    testWidgets('N-07 the speed never passes the limit', (tester) async {
      final rig = await open(tester);
      await rig.settings.update(
        rig.settings.value.copyWith(strengthLimit: 6, strength: 6),
      );
      await tester.pump();
      tester.semantics.increase(find.semantics.byLabel('Tempo'));
      await tester.pump();
      expect(rig.settings.value.strength, 6);
      expect(find.text('6 von 6'), findsOneWidget);
      tester.semantics.decrease(find.semantics.byLabel('Tempo-Grenze'));
      await tester.pump();
      expect(rig.settings.value.strengthLimit, 5);
      expect(rig.settings.value.strength, 5);
      await rig.close();
    });

    testWidgets('the value comes before the limit', (tester) async {
      final rig = await open(tester);
      expect(find.text('6 von 31'), findsOneWidget);
      await rig.close();
    });

    testWidgets('N-08 all switches are saved', (tester) async {
      final rig = await open(tester);
      final texts = {
        'Für Linkshänder': 'leftHanded',
        'Vibration': 'haptics',
        'Gas umkehren': 'invertThrottle',
        'Lenkung umkehren': 'invertSteering',
      };
      final old = {
        'leftHanded': rig.settings.value.leftHanded,
        'haptics': rig.settings.value.haptics,
        'invertThrottle': rig.settings.value.invertThrottle,
        'invertSteering': rig.settings.value.invertSteering,
      };
      for (final MapEntry(key: text, value: key) in texts.entries) {
        await tap(tester, find.text(text));
        expect(rig.store.values[key], !old[key]!, reason: key);
      }
      await rig.close();
    });
  });

  group('N-14 and licences', () {
    for (final (language, title, words) in [
      (LanguageChoice.de, 'Datenschutz', 'sammelt keine Daten'),
      (LanguageChoice.en, 'Privacy', 'collects no data'),
    ]) {
      testWidgets('privacy offline: ${language.name}', (tester) async {
        final rig = AppRig(
          tester,
          settings: AppSettings(autoConnect: false, language: language),
        );
        await rig.showApp(size: portrait);
        final isGerman = language == LanguageChoice.de;
        await tap(
          tester,
          find.bySemanticsLabel(isGerman ? 'Einstellungen' : 'Settings'),
        );
        await tap(
          tester,
          find.text(
            isGerman ? 'Lizenzen und Datenschutz' : 'Licences and privacy',
          ),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tap(tester, find.text(title));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
        expect(find.textContaining(words), findsOneWidget);
        await rig.close();
      });
    }

    testWidgets('lists the licences', (tester) async {
      final rig = AppRig(tester, settings: manual);
      Widget? opened;
      await rig.show(
        LegalScreen(onOpen: (page) => opened = page),
        size: portrait,
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump();
      expect(find.textContaining('Gabarito'), findsOneWidget);
      await tap(tester, find.text('Python-Programm'));
      expect(opened, isNotNull);
      await rig.close();
    });
  });

  group('N-10 diagnostics', () {
    testWidgets('shows real values and shares them', (tester) async {
      final rig = AppRig(tester);
      await rig.connect();
      await tester.pump(const Duration(milliseconds: 500));
      await rig.show(
        DiagnosticsScreen(session: rig.session, share: rig.gateways),
        size: portrait,
      );
      expect(find.text('Verbunden'), findsOneWidget);
      expect(find.text('Aktuell'), findsOneWidget);
      expect(find.textContaining('EE 01 3C 05'), findsOneWidget);
      expect(find.text('Akku 60 %, WLAN 5 von 6'), findsOneWidget);
      expect(
        find.text(
          'AA 01 00 00 00 00 00 00 00 00 00\n'
          '00 00 00 00 00 00 00 00 00 82 BB',
        ),
        findsOneWidget,
      );
      expect(find.text('Stillstand'), findsOneWidget);

      await tap(tester, find.text('Bericht teilen'));
      final report = rig.gateways.shared.single;
      expect(report, contains('Yapwheel $appVersion'));
      expect(report, contains('TCP 2000, HTTP 8080, UDP 8081'));
      expect(report, contains('EE 01 3C 05'));

      rig.gateways.works = false;
      await tap(tester, find.text('Bericht teilen'));
      expect(find.textContaining('lässt sich nicht teilen'), findsOneWidget);
      await rig.close();
    });

    testWidgets('throttle and steering of the last packet', (tester) async {
      final rig = AppRig(tester);
      await rig.connect();
      rig.session.input.keyDown(DriveDirection.forward);
      await tester.pump(const Duration(milliseconds: 300));
      final (throttle, steering) = Diagnostics.of(rig.session).lastAxes!;
      expect((throttle, steering), (6, 0));
      await rig.show(
        DiagnosticsScreen(session: rig.session, share: rig.gateways),
        size: portrait,
      );
      expect(find.text('Gas 6, Lenkung 0'), findsOneWidget);
      await rig.close();
    });

    testWidgets('without a connection it stays honest', (tester) async {
      final rig = AppRig(tester, settings: manual);
      await rig.show(
        DiagnosticsScreen(session: rig.session, share: rig.gateways),
        size: portrait,
      );
      expect(find.text('Getrennt'), findsOneWidget);
      expect(find.text('Noch kein Paket'), findsNWidgets(2));
      await rig.close();
    });

    testWidgets('nonsense from the robot is shown raw', (tester) async {
      final rig = AppRig(tester);
      rig.robot.battery = 200;
      await rig.connect();
      await rig.show(
        DiagnosticsScreen(session: rig.session, share: rig.gateways),
        size: portrait,
      );
      expect(find.text('Akku-Byte 200, WLAN-Byte 5'), findsOneWidget);
      expect(Diagnostics.of(rig.session).status!.battery, 200);
      await rig.close();
    });
  });

  group('N-09 practice mode', () {
    testWidgets('starts from the settings and ends with its robot', (
      tester,
    ) async {
      final rig = AppRig(tester, settings: manual);
      await rig.showApp(size: portrait);
      await tap(tester, find.bySemanticsLabel('Einstellungen'));
      await tap(tester, find.text('Übungsmodus'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(rig.practice.isRunning, isTrue);
      expect(find.byType(CockpitScreen), findsOneWidget);
      expect(find.byType(SettingsScreen), findsNothing);
      expect(rig.session.isPractice, isTrue);
      expect(find.textContaining('Übung'), findsWidgets);
      await tester.tap(find.bySemanticsLabel('Verbindung trennen'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(rig.practice.isRunning, isFalse);
      expect(find.byType(StartScreen), findsOneWidget);
      await rig.close();
    });

    testWidgets('explains when it cannot start', (tester) async {
      final rig = AppRig(tester, settings: manual);
      rig.practice.works = false;
      await rig.showApp(size: portrait);
      await tap(tester, find.bySemanticsLabel('Einstellungen'));
      await tap(tester, find.text('Übungsmodus'));
      expect(find.textContaining('startet nicht'), findsOneWidget);
      expect(rig.phase, LinkPhase.disconnected);
      await rig.close();
    });
  });

  testWidgets('N-12 the language changes at once', (tester) async {
    final rig = AppRig(tester, settings: manual);
    await rig.showApp(size: portrait);
    await tap(tester, find.bySemanticsLabel('Einstellungen'));
    await tap(tester, find.text('Sprache'));
    await tap(tester, find.text('English'));
    expect(find.text('Language'), findsOneWidget);
    expect(rig.store.values['locale'], 'en');
    await rig.close();
  });

  for (final look in LookChoice.values) {
    testWidgets('all pages fit everywhere at 200 %, ${look.name}', (
      tester,
    ) async {
      final rig = AppRig(
        tester,
        repository: repository,
        settings: AppSettings(look: look),
      );
      await rig.connect();
      final pages = <Widget Function()>[
        () => settingsScreen(rig),
        () => DriveSettingsScreen(settings: rig.settings),
        () => DiagnosticsScreen(session: rig.session, share: rig.gateways),
        () => LegalScreen(onOpen: (_) {}),
        () => LanguageScreen(settings: rig.settings),
      ];
      for (final page in pages) {
        for (final locale in ['de', 'en']) {
          for (final size in const [
            Size(320, 568),
            Size(568, 320),
            Size(820, 1180),
          ]) {
            await rig.show(
              page(),
              size: size,
              textScale: 2,
              locale: Locale(locale),
            );
            if (hasRoomForWords(size)) {
              expect(brokenWords(tester), isEmpty, reason: '$locale $size');
            }
            expect(
              tester.takeException(),
              isNull,
              reason: '${page().runtimeType} $locale $size',
            );
          }
        }
      }
      await rig.close();
    });
  }
}
