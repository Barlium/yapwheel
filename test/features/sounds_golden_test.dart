@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/features/sounds/sounds_screen.dart';

import '../support/app_rig.dart';

void main() {
  for (final (name, size, filled) in [
    ('sounds_portrait', const Size(390, 844), true),
    ('sounds_landscape', const Size(844, 390), true),
    ('sounds_empty', const Size(390, 844), false),
  ]) {
    testWidgets(name, (tester) async {
      final rig = AppRig(tester);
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
        matchesGoldenFile('goldens/$name.png'),
      );
      await rig.close();
    });
  }
}
