import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/audio/pcm.dart';

import '../../support/bytes.dart';

void main() {
  Uint8List pcm(List<int> samples) =>
      encodePcm16([for (final sample in samples) sample.toDouble()]);

  test('volume rounds towards zero', () {
    expect(scalePcm16(pcm([-32000, 0, 32000]), 40), pcm([-12800, 0, 12800]));
    expect(scalePcm16(pcm([-3, 3, -1, 1]), 50), pcm([-1, 1, 0, 0]));
    expect(scalePcm16(pcm([-32768, 32767]), 100), pcm([-32768, 32767]));
    expect(scalePcm16(pcm([-32768, 32767]), 0), pcm([0, 0]));
  });

  test('volume refuses broken input', () {
    expect(() => scalePcm16(Uint8List(3), 40), throwsArgumentError);
    expect(() => scalePcm16(Uint8List(2), 101), throwsRangeError);
    expect(() => scalePcm16(Uint8List(2), -1), throwsRangeError);
  });

  test('volume matches the original program', () {
    final cases = loadFixture<Map<String, Object?>>('audio_blocks');
    expect(cases, hasLength(20));
    for (final entry in cases) {
      final input = fromHex(entry['input']! as String);
      final percent = entry['percent']! as int;
      expect(scalePcm16(input, percent), fromHex(entry['output']! as String));
    }
  });

  test('encoding limits instead of wrapping around', () {
    expect(decodePcm16(encodePcm16([40000, -40000, .6])), [32767, -32768, 1]);
  });

  test('packets have exactly 1280 bytes, whatever the blocks are', () {
    final all = Uint8List.fromList([for (var i = 0; i < 5000; i++) i & 255]);
    for (final size in [2, 999, 1280, 5000]) {
      final builder = PacketBuilder();
      final packets = [
        for (var i = 0; i < all.length; i += size)
          ...builder.add(all.sublist(i, (i + size).clamp(0, all.length))),
      ];
      expect(packets, hasLength(3));
      expect(packets.every((packet) => packet.length == 1280), isTrue);
      expect(packets.expand((packet) => packet), all.take(3 * 1280));
    }
  });

  test('a sound is filled up with silence', () {
    final packets = packetsOf(Uint8List(1282)..fillRange(0, 1282, 7));
    expect(packets.map((packet) => packet.length), [1280, 1280]);
    expect(packets.last.take(3), [7, 7, 0]);
    expect(packetsOf(Uint8List(0)), isEmpty);
  });

  test('loudness lies between 0 and 1 and grows', () {
    expect(loudness([]), 0);
    expect(loudness([0, 0]), 0);
    final quiet = loudness([300, -300]), loud = loudness([9000, -9000]);
    expect(quiet, inExclusiveRange(0, loud));
    expect(loudness([32767, -32768]), 1);
  });
}
