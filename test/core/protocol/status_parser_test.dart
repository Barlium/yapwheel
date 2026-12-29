import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/protocol/status_parser.dart';

import '../../support/bytes.dart';

void main() {
  const sample = 'ee013c050000000000000000000000000000000000dd';
  late StatusParser parser;
  setUp(() => parser = StatusParser());

  List<String> feed(List<int> data) => [
    for (final status in parser.feed(data)) toHex(status.bytes),
  ];

  test('sample status means battery 60 and Wi-Fi 5', () {
    final status = parser.feed(fromHex(sample)).single;
    expect(status.battery, 60);
    expect(status.wifi, 5);
    expect(status.hasValidWifi, isTrue);
  });

  test('one byte per call', () {
    final bytes = fromHex(sample);
    for (var i = 0; i < 21; i++) {
      expect(feed([bytes[i]]), isEmpty);
    }
    expect(feed([bytes[21]]), [sample]);
  });

  test('noise in front, split and joined packets, wrong end', () {
    final frame = fromHex('ee010203${'00' * 17}dd');
    final hex = toHex(frame);
    expect(feed([...'noise'.codeUnits, ...frame.take(9)]), isEmpty);
    expect(feed([...frame.skip(9), ...frame]), [hex, hex]);
    expect(feed([...frame.take(21), 0, ...frame]), [hex]);
  });

  test('start mark inside a packet does not split it', () {
    const hex = 'ee01eeee00000000ee0000000000000000000000eedd';
    expect(feed(fromHex(hex)), [hex]);
  });

  test('nonsense values are passed on, not dropped', () {
    final status = parser.feed(fromHex('ee01ff07${'00' * 17}dd')).single;
    expect(status.battery, 255);
    expect(status.hasValidWifi, isFalse);
  });

  test('result does not change with later data', () {
    final first = parser.feed(fromHex(sample)).single;
    parser.feed(Uint8List(5000)..fillRange(0, 5000, 0xee));
    expect(toHex(first.bytes), sample);
  });

  test('50 cut up streams match the Python original', () {
    final streams = loadFixture<List<Object?>>('status_streams');
    expect(streams, hasLength(50));
    for (final stream in streams) {
      parser = StatusParser();
      for (final step in stream.cast<Map<String, Object?>>()) {
        expect(feed(fromHex(step['chunk']! as String)), step['frames']);
      }
    }
  });
}
