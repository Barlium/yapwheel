import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/config/app_version.dart';

void main() {
  /// Only the words, without Markdown.
  String words(String text) => text
      .replaceAll(RegExp('^#+ ', multiLine: true), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  test('N-14 PRIVACY.md says the same as the app', () {
    final page = words(File('PRIVACY.md').readAsStringSync());
    for (final language in ['de', 'en']) {
      final app = words(
        File('assets/privacy/$language.txt').readAsStringSync(),
      );
      expect(page, contains(app), reason: language);
    }
  });

  test('the shown version is the built version', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('version: $appVersion+'));
  });
}
