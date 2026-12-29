import 'dart:typed_data';

enum MicFailure { denied, busy }

class MicException implements Exception {
  const MicException(this.failure, [this.detail = '']);

  final MicFailure failure;
  final String detail;

  @override
  String toString() => 'MicException(${failure.name}): $detail';
}

/// Running recording: 16-bit little endian mono samples.
class MicStream {
  MicStream({required this.sampleRate, required this.chunks});

  /// What the device really delivers. May differ from the requested rate and
  /// change while recording, for example when a headset connects.
  int sampleRate;

  /// Ends or fails when the system takes the microphone away.
  final Stream<Uint8List> chunks;
}

abstract interface class MicSource {
  /// Throws a [MicException].
  Future<MicStream> start();

  Future<void> stop();
}
