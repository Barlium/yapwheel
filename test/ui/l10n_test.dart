import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/data/app_settings.dart';

import '../support/app_rig.dart';

Map<String, Object?> _arb(String locale) =>
    jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
        as Map<String, Object?>;

Set<String> _keys(Map<String, Object?> arb) =>
    arb.keys.where((key) => !key.startsWith('@')).toSet();

void main() {
  test('N-12 German and English contain the same texts, none empty', () {
    final de = _arb('de'), en = _arb('en');
    expect(_keys(de), _keys(en));
    for (final arb in [de, en]) {
      for (final key in _keys(arb)) {
        expect((arb[key]! as String).trim(), isNotEmpty, reason: key);
      }
    }
  });

  testWidgets('N-12 the app follows the requested language', (tester) async {
    final rig = AppRig(tester, settings: const AppSettings(autoConnect: false));
    tester.platformDispatcher.localesTestValue = const [Locale('de', 'AT')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await rig.showApp(settle: true);
    expect(find.text('Verbinden'), findsOneWidget);
    tester.platformDispatcher.localesTestValue = const [Locale('fr')];
    await tester.pumpAndSettle();
    expect(find.text('Connect'), findsOneWidget, reason: 'unknown language');
    await rig.settings.update(
      rig.settings.value.copyWith(language: LanguageChoice.de),
    );
    await tester.pumpAndSettle();
    expect(find.text('Verbinden'), findsOneWidget);
    await rig.close();
  });
}
