import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/protocol/control_packet.dart';
import 'package:yapwheel/core/protocol/protocol_constants.dart';

import '../../support/bytes.dart';

void main() {
  const vectors = [
    (0, 0, 'aa0100000000000000000000000000000000000082bb'),
    (31, 0, 'aa01000000000000001f00000000000000000000a1bb'),
    (-31, 0, 'aa01000000000000009f0000000000000000000021bb'),
    (0, 31, 'aa0100000000001f00000000000000000000000063bb'),
    (0, -31, 'aa0100000000009f000000000000000000000000e3bb'),
    (6, 0, 'aa0100000000000000060000000000000000000088bb'),
    (6, -6, 'aa0100000000008600060000000000000000000002bb'),
    (-12, 20, 'aa01000000000014008c00000000000000000000fabb'),
  ];
  for (final (throttle, steering, hex) in vectors) {
    test('packet for throttle $throttle, steering $steering', () {
      final packet = buildControlPacket(throttle: throttle, steering: steering);
      expect(toHex(packet), hex);
    });
  }

  test('all 63 x 63 packets match the Python original', () {
    final cases = loadFixture<Map<String, Object?>>('control_packets');
    expect(cases, hasLength(63 * 63));
    for (final item in cases) {
      final throttle = item['throttle']! as int;
      final steering = item['steering']! as int;
      final packet = buildControlPacket(throttle: throttle, steering: steering);
      expect(toHex(packet), item['packet'], reason: '$throttle/$steering');
    }
  });

  test('checksum with every field filled', () {
    expect(packetChecksum(List.generate(22, (i) => i)), 0xef);
    expect(packetChecksum(List.filled(22, 0xff)), 0x7c);
  });

  test('checksum ignores the marks and its own byte', () {
    final packet = buildControlPacket();
    packet[0] = 0;
    packet[20] = 0xff;
    packet[21] = 0;
    expect(packetChecksum(packet), 0x82);
  });

  test('checksum rejects other lengths', () {
    expect(() => packetChecksum(List.filled(21, 0)), throwsArgumentError);
    expect(() => packetChecksum(List.filled(23, 0)), throwsArgumentError);
  });

  test('SAFE-10 axes outside -31 to 31 throw', () {
    for (final value in [-32, 32, 1000]) {
      expect(() => buildControlPacket(throttle: value), throwsArgumentError);
      expect(() => buildControlPacket(steering: value), throwsArgumentError);
    }
  });

  test('decodes axes', () {
    expect(decodeAxis(0x9f), -31);
    expect(decodeAxis(0x1f), 31);
    expect(decodeAxis(0), 0);
  });

  test('protocol numbers and time limits stay as specified', () {
    expect(RobotDefaults.host, '192.168.10.123');
    expect(RobotDefaults.controlPort, 2000);
    expect(RobotDefaults.cameraPort, 8080);
    expect(RobotDefaults.audioPort, 8081);
    expect(ControlTiming.connectTimeout.inMilliseconds, 3000);
    expect(ControlTiming.keepAlive.inMilliseconds, 150);
    expect(ControlTiming.minimumGap.inMilliseconds, 40);
    expect(ControlTiming.statusTimeout.inMilliseconds, 2000);
    expect(ControlTiming.heartbeatTimeout.inMilliseconds, 750);
    expect(AudioFormat.packetBytes, 1280);
    expect(AudioFormat.packetMicros, closeTo(58050, 1));
  });
}
