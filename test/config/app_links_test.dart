import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/config/app_links.dart';

void main() {
  test('N-13 accepts an https address unchanged', () {
    const url = 'https://example.com/team/app';
    expect(AppLinks.parseHttps(url).toString(), url);
  });

  for (final value in [
    '',
    ' ',
    'http://example.com/app',
    'nonsense',
    'https://',
    'https:///path',
    'ht!tp://%%%',
    'javascript:alert(1)',
  ]) {
    test('N-13 rejects "$value"', () {
      expect(AppLinks.parseHttps(value), isNull);
    });
  }
}
