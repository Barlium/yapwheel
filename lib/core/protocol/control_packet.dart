import 'dart:typed_data';

import 'protocol_constants.dart';

const _added = [1, 2, 4, 7, 11, 16];
const _subtracted = [3, 5, 6, 8, 9, 10, 12, 13, 14, 15, 17, 18, 19];
const _checksumSeed = 0x7c;

/// Checksum stored at byte 20 of a control packet.
int packetChecksum(List<int> packet) {
  if (packet.length != ControlLayout.size) {
    throw ArgumentError('Expected a ${ControlLayout.size}-byte control packet');
  }
  var sum = _checksumSeed;
  for (final index in _added) {
    sum += packet[index];
  }
  for (final index in _subtracted) {
    sum -= packet[index];
  }
  return ~sum & 0xff;
}

/// Sign and magnitude, not two's complement.
///
/// SAFE-10: values outside -31 to 31 throw instead of being sent.
int encodeAxis(int value) {
  if (value < -ControlLayout.maxAxis || value > ControlLayout.maxAxis) {
    throw ArgumentError.value(value, 'value', 'Axis must be -31 to 31');
  }
  return value >= 0 ? value : 0x80 | -value;
}

/// Inverse of [encodeAxis].
int decodeAxis(int byte) => byte & 0x80 == 0 ? byte : -(byte & 0x7f);

/// Packet that makes the robot move. Both axes at 0 is the neutral packet.
Uint8List buildControlPacket({int throttle = 0, int steering = 0}) {
  final packet = Uint8List(ControlLayout.size);
  packet[0] = ControlLayout.startMark;
  packet[1] = ControlLayout.version;
  packet[ControlLayout.steeringIndex] = encodeAxis(steering);
  packet[ControlLayout.throttleIndex] = encodeAxis(throttle);
  packet[ControlLayout.checksumIndex] = packetChecksum(packet);
  packet[ControlLayout.size - 1] = ControlLayout.endMark;
  return packet;
}
