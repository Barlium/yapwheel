import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/protocol/frame_parser.dart';
import 'package:yapwheel/core/protocol/protocol_constants.dart';

void main() {
  final first = [0xff, 0xd8, 1, 0xff, 2, 0xff, 0xd9];
  final second = [0xff, 0xd8, 9, 8, 7, 6, 0xff, 0xd9];
  List<int> withLength(List<int> jpeg) => [
    ...ascii.encode('--frame\r\nContent-Type: image/jpeg\r\n'),
    ...ascii.encode('CONTENT-length: ${jpeg.length}\r\n\r\n'),
    ...jpeg,
    ...ascii.encode('\r\n'),
  ];
  List<int> withoutLength(List<int> jpeg) => [
    ...ascii.encode('--frame\r\n\r\n'),
    ...jpeg,
  ];

  for (final (name, wrap) in [
    ('with Content-Length', withLength),
    ('without Content-Length', withoutLength),
  ]) {
    test('every possible cut of a stream $name', () {
      final stream = [...wrap(first), ...wrap(second)];
      for (var cut = 0; cut <= stream.length; cut++) {
        final parser = FrameParser();
        final frames = [
          ...parser.feed(stream.sublist(0, cut)),
          ...parser.feed(stream.sublist(cut)),
        ];
        expect(frames, [first, second], reason: 'cut at $cut');
      }
    });

    test('byte by byte $name', () {
      final parser = FrameParser();
      final frames = [
        for (final byte in [...wrap(first), ...wrap(second)])
          ...parser.feed([byte]),
      ];
      expect(frames, [first, second]);
    });
  }

  test('the length wins over an end mark inside the frame', () {
    final jpeg = [0xff, 0xd8, 0xff, 0xd9, 5, 5, 0xff, 0xd9];
    expect(FrameParser().feed(withLength(jpeg)), [jpeg]);
  });

  test('the last length before the frame counts', () {
    final stream = [
      ...ascii.encode('Content-Length: 4\r\n'),
      ...withLength(first),
    ];
    expect(FrameParser().feed(stream), [first]);
  });

  test('a cut off frame is not delivered', () {
    expect(FrameParser().feed(withLength(first)..length -= 4), isEmpty);
    expect(FrameParser().feed(first.sublist(0, 6)), isEmpty);
  });

  test('impossible lengths are errors', () {
    for (final size in ['0', '3', '2097153', '99999999999999999999999']) {
      final header = ascii.encode('Content-Length: $size\r\n\r\n');
      expect(
        () => FrameParser().feed([...header, 0xff, 0xd8]),
        throwsA(isA<CameraStreamException>()),
        reason: size,
      );
    }
    expect(const CameraStreamException('x').toString(), contains('x'));
  });

  test('a frame without an end is limited to 2 MiB', () {
    final parser = FrameParser();
    expect(parser.feed([0xff, 0xd8]), isEmpty);
    expect(parser.feed(Uint8List(CameraLimits.maxFrameBytes - 2)), isEmpty);
    expect(() => parser.feed([0]), throwsA(isA<CameraStreamException>()));
  });

  test('garbage without a frame does not pile up', () {
    final parser = FrameParser();
    // The length is pushed out of the kept 8192 bytes, so it no longer counts.
    parser.feed(ascii.encode('Content-Length: 5\r\n'));
    parser.feed(Uint8List(8192));
    expect(parser.feed(first), [first]);
  });
}
