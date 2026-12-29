import 'dart:typed_data';

/// Bytes the robot appends: four length bytes and the moved end of the image.
const _trailerBytes = 4;
const _shortestFrame = 263;

/// Whether [payload] is altered the way the robot does it. Anything else is
/// treated as an ordinary JPEG.
bool isScrambledFrame(Uint8List payload) {
  final size = payload.length;
  return size >= _shortestFrame &&
      ByteData.sublistView(payload).getUint32(size - 6) == size - _trailerBytes;
}

/// Undoes the robot's change to a camera frame. Never modifies [payload].
Uint8List restoreCameraFrame(Uint8List payload) {
  final size = payload.length;
  if (size < _shortestFrame) throw const FormatException('Frame too short');
  if (!isScrambledFrame(payload)) {
    throw const FormatException('Length trailer mismatch');
  }
  final imageLength = size - _trailerBytes;
  final frame = Uint8List.fromList(payload);
  frame[size - 6] = frame[size - 2];
  frame[size - 5] = frame[size - 1];
  frame[size - 4] = 0;
  frame[_flippedByte(frame, imageLength)] ^= 0xff;
  return Uint8List.sublistView(frame, 0, imageLength);
}

/// Restores robot frames and returns ordinary JPEGs unchanged.
Uint8List cleanCameraFrame(Uint8List payload) =>
    isScrambledFrame(payload) ? restoreCameraFrame(payload) : payload;

/// Alters [jpeg] like the robot does. Inverse of [restoreCameraFrame], used by
/// the simulator. Needs at least 1000 bytes so the changed bytes are apart.
Uint8List scrambleCameraFrame(Uint8List jpeg) {
  if (jpeg.length < 1000) throw ArgumentError('JPEG too short to scramble');
  final imageLength = jpeg.length;
  final size = imageLength + _trailerBytes;
  final frame = Uint8List(size)..setAll(0, jpeg);
  frame[_flippedByte(frame, imageLength)] ^= 0xff;
  frame[size - 2] = jpeg[imageLength - 2];
  frame[size - 1] = jpeg[imageLength - 1];
  ByteData.sublistView(frame).setUint32(size - 6, imageLength);
  return frame;
}

int _flippedByte(Uint8List frame, int imageLength) {
  final size = frame.length;
  return imageLength ~/ 2 + (frame[size - 149] + frame[size - 263]) % 10;
}
