import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/data/app_settings.dart';
import 'package:yapwheel/features/cockpit/cockpit_screen.dart';
import 'package:yapwheel/features/connect/connecting_screen.dart';
import 'package:yapwheel/features/connect/failure_screen.dart';
import 'package:yapwheel/features/connect/start_screen.dart';
import 'package:yapwheel/features/diagnostics/diagnostics_screen.dart';
import 'package:yapwheel/features/drive_settings/drive_settings_screen.dart';
import 'package:yapwheel/features/settings/language_screen.dart';
import 'package:yapwheel/features/settings/legal_screen.dart';
import 'package:yapwheel/features/settings/settings_screen.dart';
import 'package:yapwheel/features/sounds/sounds_screen.dart';

import '../support/app_rig.dart';

/// Touch size, labels and contrast on every screen.
void main() {
  Widget cockpit(AppRig rig) => CockpitScreen(
    session: rig.session,
    onOpenDriveSettings: () async {},
    onOpenSounds: () async {},
  );

  final screens = <String, Widget Function(AppRig rig)>{
    'start': (rig) => StartScreen(
      session: rig.session,
      onOpenSettings: () {},
      onPractice: () {},
    ),
    'connecting': (rig) => ConnectingScreen(session: rig.session),
    'failure': (rig) =>
        FailureScreen(session: rig.session, onOpenDiagnostics: () {}),
    'cockpit': cockpit,
    'sounds': (rig) => SoundsScreen(session: rig.session),
    'drive settings': (rig) => DriveSettingsScreen(settings: rig.settings),
    'settings': (rig) => SettingsScreen(
      session: rig.session,
      urls: rig.gateways,
      repository: Uri.parse('https://example.com/yapwheel'),
      onOpen: (_) {},
      onPractice: () {},
      onOpenDiagnostics: () {},
      onOpenLegal: () {},
    ),
    'language': (rig) => LanguageScreen(settings: rig.settings),
    'legal': (rig) => LegalScreen(onOpen: (_) {}),
    'diagnostics': (rig) =>
        DiagnosticsScreen(session: rig.session, share: rig.gateways),
  };

  Future<void> check(WidgetTester tester) async {
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  }

  Future<void> checkContrast(WidgetTester tester) =>
      expectLater(tester, meetsGuideline(textContrastGuideline));

  for (final look in LookChoice.values) {
    for (final MapEntry(key: name, value: build) in screens.entries) {
      testWidgets('$name follows the guidelines, ${look.name}', (tester) async {
        final rig = AppRig(tester, settings: AppSettings(look: look));
        await fillSounds(rig);
        await rig.connect();
        for (final size in const [Size(390, 844), Size(844, 390)]) {
          await rig.show(build(rig), size: size);
          await check(tester);
          if (name == 'cockpit') await checkContrast(tester);
        }
        // High enough for the whole page: the guideline measures a bit around
        // every text and would take the edge of a list for its colour.
        if (name != 'cockpit') {
          for (final width in const [390.0, 844.0]) {
            await rig.show(build(rig), size: Size(width, 2400));
            await checkContrast(tester);
          }
        }
        await rig.close();
      });
    }

    for (final mode in [ControlMode.arrows, ControlMode.tilt]) {
      testWidgets(
        'cockpit with ${mode.name} follows the guidelines, ${look.name}',
        (tester) async {
          final rig = AppRig(
            tester,
            settings: AppSettings(chosenMode: mode, look: look),
          );
          await rig.connect();
          for (final size in const [Size(390, 844), Size(568, 320)]) {
            await rig.show(cockpit(rig), size: size);
            await check(tester);
            await checkContrast(tester);
          }
          await rig.close();
        },
      );
    }
  }
}
