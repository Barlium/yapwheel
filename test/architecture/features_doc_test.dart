import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('FEATURES.md names every ID with existing files', () {
    final lines = File('docs/FEATURES.md').readAsLinesSync();
    final ids = [
      for (var i = 1; i <= 21; i++) 'F-${'$i'.padLeft(2, '0')}',
      for (var i = 1; i <= 15; i++) 'N-${'$i'.padLeft(2, '0')}',
      for (var i = 1; i <= 10; i++) 'SAFE-$i',
    ];
    for (final id in ids) {
      final rows = lines.where((line) => line.startsWith('| $id |'));
      expect(rows, hasLength(1), reason: id);
      final files = [
        for (final match in RegExp(
          r'`((?:lib|test)/[^`]+\.dart)`',
        ).allMatches(rows.single))
          match[1]!,
      ];
      expect(files.where((file) => file.startsWith('lib/')), isNotEmpty);
      expect(files.where((file) => file.startsWith('test/')), isNotEmpty);
      for (final file in files) {
        expect(File(file).existsSync(), isTrue, reason: '$id: $file');
      }
    }
  });
}
