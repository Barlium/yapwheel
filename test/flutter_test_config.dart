import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

/// Real fonts instead of boxes, for layout and golden images.
///
/// Does not start the widget binding: that would replace the HTTP client in
/// the network tests with a mock.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  Future<ByteData> font(String name) async =>
      ByteData.sublistView(File('assets/fonts/$name.ttf').readAsBytesSync());
  final barlow = FontLoader('Barlow');
  for (final weight in ['Medium', 'SemiBold', 'Bold']) {
    barlow.addFont(font('Barlow-$weight'));
  }
  await barlow.load();
  await (FontLoader(
    'BarlowCondensed',
  )..addFont(font('BarlowCondensed-Bold'))).load();
  await testMain();
}
