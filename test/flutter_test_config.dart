import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/tolerant_golden_comparator.dart';

/// Real fonts instead of boxes, for layout and golden images.
///
/// Does not start the widget binding: that would replace the HTTP client in
/// the network tests with a mock.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  Future<ByteData> font(String name) async =>
      ByteData.sublistView(File('assets/fonts/$name.ttf').readAsBytesSync());
  const families = {
    'Gabarito': ['Bold', 'ExtraBold'],
    'Figtree': ['Medium', 'SemiBold'],
    'Anton': ['Regular'],
    'Oswald': ['Medium', 'SemiBold'],
  };
  for (final MapEntry(key: family, value: weights) in families.entries) {
    final loader = FontLoader(family);
    for (final weight in weights) {
      loader.addFont(font('$family-$weight'));
    }
    await loader.load();
  }
  final comparator = goldenFileComparator;
  if (Platform.environment['CI'] == 'true' &&
      comparator is LocalFileComparator) {
    goldenFileComparator = TolerantGoldenComparator(
      comparator.basedir.resolve('flutter_test_config.dart'),
    );
  }
  await testMain();
}
