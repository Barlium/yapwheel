import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'tolerant_golden_comparator.dart';

/// A white PNG whose first [black] pixels are black.
Future<Uint8List> _png(int width, int height, {int black = 0}) async {
  final pixels = Uint8List(width * height * 4)
    ..fillRange(0, width * height * 4, 255);
  for (var i = 0; i < black; i++) {
    pixels.fillRange(i * 4, i * 4 + 3, 0);
  }
  final buffer = await ui.ImmutableBuffer.fromUint8List(pixels);
  final descriptor = ui.ImageDescriptor.raw(
    buffer,
    width: width,
    height: height,
    pixelFormat: ui.PixelFormat.rgba8888,
  );
  final codec = await descriptor.instantiateCodec();
  final image = (await codec.getNextFrame()).image;
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

void main() {
  late Directory folder;
  late TolerantGoldenComparator comparator;
  final golden = Uri.parse('golden.png');

  setUp(() async {
    folder = Directory.systemTemp.createTempSync('golden');
    File('${folder.path}/golden.png').writeAsBytesSync(await _png(100, 100));
    comparator = TolerantGoldenComparator(
      Uri.file('${folder.path}/some_test.dart'),
    );
  });
  tearDown(() => folder.deleteSync(recursive: true));

  test('accepts the same image and a difference up to the limit', () async {
    expect(await comparator.compare(await _png(100, 100), golden), isTrue);
    expect(
      await comparator.compare(await _png(100, 100, black: 50), golden),
      isTrue,
    );
  });

  test('rejects a difference above the limit', () async {
    await expectLater(
      comparator.compare(await _png(100, 100, black: 51), golden),
      throwsA(isA<FlutterError>()),
    );
  });

  test('rejects another image size', () async {
    await expectLater(
      comparator.compare(await _png(100, 101), golden),
      throwsA(isA<FlutterError>()),
    );
  });
}
