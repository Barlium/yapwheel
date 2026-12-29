import 'dart:typed_data';

class DatagramException implements Exception {
  const DatagramException(this.detail);

  final String detail;

  @override
  String toString() => 'DatagramException: $detail';
}

/// The UDP channel for sound.
abstract interface class DatagramSink {
  /// Throws a [DatagramException] when the local port is taken.
  Future<void> open({
    required String host,
    required int port,
    required int localPort,
  });

  /// Throws a [DatagramException] when the packet cannot be sent.
  void send(Uint8List packet);

  void close();
}

typedef DatagramSinkFactory = DatagramSink Function();
