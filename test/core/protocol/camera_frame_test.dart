import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/protocol/camera_frame.dart';

import '../../support/bytes.dart';

void main() {
  Uint8List sample() {
    final frame = Uint8List.fromList([
      for (var i = 0; i < 300; i++) (i * 37 + 11) % 256,
    ]);
    frame.setAll(294, [0x00, 0x00, 0x01, 0x28, 0xff, 0xd9]);
    return frame;
  }

  test('known frame: offset 150 and 296 bytes', () {
    final frame = sample();
    expect(frame[150], 0xb9);
    final expected = sample()
      ..[150] = 0x46
      ..[294] = 0xff
      ..[295] = 0xd9;
    final image = restoreCameraFrame(frame);
    expect(image, hasLength(296));
    expect(image, expected.sublist(0, 296));
    expect(frame, sample(), reason: 'the input must stay unchanged');
  });

  test('odd image length', () {
    final frame = Uint8List(301)
      ..setAll(295, [0x00, 0x00, 0x01, 0x29, 0xff, 0xd9]);
    final image = restoreCameraFrame(frame);
    expect(image[148], 0xff);
    expect(image.sublist(295), [0xff, 0xd9]);
  });

  test('too short or without a matching length', () {
    expect(() => restoreCameraFrame(Uint8List(262)), throwsFormatException);
    expect(() => restoreCameraFrame(Uint8List(300)), throwsFormatException);
    expect(() => scrambleCameraFrame(Uint8List(999)), throwsArgumentError);
  });

  test('ordinary JPEGs pass unchanged', () {
    final jpeg = Uint8List.fromList([0xff, 0xd8, 1, 2, 3, 0xff, 0xd9]);
    expect(cleanCameraFrame(jpeg), same(jpeg));
    expect(cleanCameraFrame(Uint8List(500)), Uint8List(500));
  });

  test('200 frames match the Python original', () {
    final cases = loadFixture<Map<String, Object?>>('camera_frames');
    expect(cases, hasLength(200));
    for (final item in cases) {
      final image = cleanCameraFrame(fromHex(item['payload']! as String));
      expect(toHex(image), item['image']);
    }
  });

  test('restore undoes scramble for 500 random frames', () {
    final random = Random(42);
    for (var i = 0; i < 500; i++) {
      final jpeg = Uint8List.fromList(
        List.generate(1000 + random.nextInt(900), (_) => random.nextInt(256)),
      );
      final before = Uint8List.fromList(jpeg);
      final scrambled = scrambleCameraFrame(jpeg);
      expect(scrambled.sublist(0, jpeg.length), isNot(jpeg));
      expect(restoreCameraFrame(scrambled), before);
      expect(jpeg, before);
    }
  });
}
