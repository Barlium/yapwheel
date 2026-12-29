import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/app.dart';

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
    await tester.pumpWidget(const YapwheelApp(locale: Locale('de')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Inoffizielle'), findsOneWidget);
    await tester.pumpWidget(const YapwheelApp(locale: Locale('en')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Unofficial'), findsOneWidget);
  });
}
