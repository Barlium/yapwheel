import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Iterable<File> _dartFiles(String folder) =>
    Directory(folder)
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));

Iterable<String> _imports(File file) => RegExp(
  r'''^(?:import|export) ['"](.+?)['"]''',
  multiLine: true,
).allMatches(file.readAsStringSync()).map((match) => match[1]!);

void main() {
  test('lib/core knows neither Flutter nor the layers above', () {
    for (final file in _dartFiles('lib/core')) {
      for (final import in _imports(file)) {
        expect(import, isNot(startsWith('package:')), reason: file.path);
        expect(import, isNot(startsWith('dart:ui')), reason: file.path);
        expect(
          import,
          isNot(matches(r'(features|platform|session|data|ui|config|l10n)/')),
          reason: file.path,
        );
      }
    }
  });

  test('core and features reach the outside only through interfaces', () {
    final direct = RegExp(
      r'\b(Socket\.|HttpClient\(|Timer[(.]|DateTime\.now|MethodChannel\()',
    );
    for (final folder in ['lib/core', 'lib/features']) {
      if (!Directory(folder).existsSync()) continue;
      for (final file in _dartFiles(folder)) {
        // The simulator is the robot's side and needs real sockets.
        if (file.path.endsWith('robot_simulator.dart')) continue;
        expect(
          file.readAsStringSync(),
          isNot(matches(direct)),
          reason: file.path,
        );
      }
    }
  });

  test('features do not import each other', () {
    final features = Directory('lib/features');
    if (!features.existsSync()) return;
    for (final feature in features.listSync().whereType<Directory>()) {
      final own = feature.path.split('/').last;
      for (final file in _dartFiles(feature.path)) {
        for (final import in _imports(file)) {
          final other = RegExp(r'^\.\./(?!\.\.)(\w+)/').firstMatch(import)?[1];
          expect(other == null || other == own, isTrue, reason: file.path);
        }
      }
    }
  });
}
