@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/data/app_settings.dart';
import 'package:yapwheel/features/diagnostics/diagnostics_screen.dart';
import 'package:yapwheel/features/drive_settings/drive_settings_screen.dart';
import 'package:yapwheel/features/settings/language_screen.dart';
import 'package:yapwheel/features/settings/legal_screen.dart';
import 'package:yapwheel/features/settings/settings_screen.dart';

import '../support/app_rig.dart';

void main() {
  final pages = <String, Widget Function(AppRig rig)>{
    'settings': (rig) => SettingsScreen(
      session: rig.session,
      urls: rig.gateways,
      repository: rig.services.repository,
      onOpen: (_) {},
      onPractice: () {},
      onOpenDiagnostics: () {},
      onOpenLegal: () {},
    ),
    'drive_settings': (rig) => DriveSettingsScreen(settings: rig.settings),
    'diagnostics': (rig) =>
        DiagnosticsScreen(session: rig.session, share: rig.gateways),
    'language': (rig) => LanguageScreen(settings: rig.settings),
    'legal': (rig) => LegalScreen(onOpen: (_) {}),
  };
  for (final MapEntry(key: name, value: build) in pages.entries) {
    for (final (suffix, size) in [
      ('portrait', const Size(390, 844)),
      ('landscape', const Size(844, 390)),
    ]) {
      for (final look in LookChoice.values) {
        testWidgets('${name}_$suffix ${look.name}', (tester) async {
          final rig = AppRig(
            tester,
            settings: AppSettings(look: look),
            repository: Uri.parse('https://example.com/yapwheel'),
          );
          if (name == 'diagnostics') await rig.connect();
          await rig.show(
            build(rig),
            size: size,
            padding: size.width < size.height
                ? const EdgeInsets.fromLTRB(0, 48, 0, 20)
                : const EdgeInsets.symmetric(horizontal: 44),
          );
          await expectLater(
            find.byKey(appRigScreen),
            matchesGoldenFile(goldenFile('${name}_$suffix', look)),
          );
          await rig.close();
        });
      }
    }
  }
}
