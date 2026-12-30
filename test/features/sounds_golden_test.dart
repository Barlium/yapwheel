@Tags(['golden'])
library;

import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/data/app_settings.dart';
import 'package:yapwheel/features/sounds/sounds_screen.dart';

import '../support/app_rig.dart';

void main() {
  for (final (name, size, filled) in [
    ('sounds_portrait', const Size(390, 844), true),
    ('sounds_landscape', const Size(844, 390), true),
    ('sounds_empty', const Size(390, 844), false),
  ]) {
    for (final look in LookChoice.values) {
      testWidgets('$name ${look.name}', (tester) async {
        final rig = AppRig(tester, settings: AppSettings(look: look));
        if (filled) await fillSounds(rig);
        await rig.connect();
        await rig.show(
          SoundsScreen(session: rig.session),
          size: size,
          padding: size.width < size.height
              ? const EdgeInsets.fromLTRB(0, 48, 0, 20)
              : const EdgeInsets.symmetric(horizontal: 44),
        );
        if (filled) {
          await tester.tap(find.bySemanticsLabel('Hallo zusammen abspielen'));
          await tester.pump(const Duration(milliseconds: 200));
        }
        await expectLater(
          find.byKey(appRigScreen),
          matchesGoldenFile(goldenFile(name, look)),
        );
        await rig.close();
      });
    }
  }

  for (final look in LookChoice.values) {
    testWidgets('sound import ${look.name}', (tester) async {
      final rig = AppRig(tester, settings: AppSettings(look: look));
      await fillSounds(rig);
      await rig.connect();
      await rig.show(
        SoundsScreen(session: rig.session),
        size: const Size(390, 844),
        padding: const EdgeInsets.fromLTRB(0, 48, 0, 20),
      );
      rig.gateways.offer('Guten_Morgen.mp3', Uint8List(8));
      await tester.tap(find.bySemanticsLabel('Datei importieren'));
      await tester.pump(const Duration(milliseconds: 200));
      rig.decoder.run!.report(.75);
      await tester.pump();
      await expectLater(
        find.byKey(appRigScreen),
        matchesGoldenFile(goldenFile('sounds_import', look)),
      );
      await rig.close();
    });

    testWidgets('sound dialogs ${look.name}', (tester) async {
      final rig = AppRig(tester, settings: AppSettings(look: look));
      await fillSounds(rig);
      await rig.show(
        SoundsScreen(session: rig.session),
        size: const Size(390, 844),
      );
      await tester.tap(find.bySemanticsLabel('Hallo zusammen bearbeiten'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(WidgetsApp),
        matchesGoldenFile(goldenFile('sound_dialog', look)),
      );
      await tester.tap(find.bySemanticsLabel('Löschen'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(WidgetsApp),
        matchesGoldenFile(goldenFile('sound_delete', look)),
      );
      await rig.close();
    });
  }
}
