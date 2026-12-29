import 'dart:io';
import 'dart:typed_data';

import '../../core/ports/datagram_sink.dart';

class UdpDatagramSink implements DatagramSink {
  RawDatagramSocket? _socket;
  late InternetAddress _address;
  late int _port;

  @override
  Future<void> open({
    required String host,
    required int port,
    required int localPort,
  }) async {
    try {
      final found = await InternetAddress.lookup(
        host,
        type: InternetAddressType.IPv4,
      );
      _address = found.first;
      _port = port;
      // Practice mode and tests never listen outside this device.
      final local = _address.isLoopback
          ? InternetAddress.loopbackIPv4
          : InternetAddress.anyIPv4;
      _socket = await RawDatagramSocket.bind(local, localPort);
    } on SocketException catch (error) {
      throw DatagramException('$error');
    }
  }

  @override
  void send(Uint8List packet) {
    try {
      final sent = _socket!.send(packet, _address, _port);
      if (sent != packet.length) throw DatagramException('sent $sent bytes');
    } on SocketException catch (error) {
      throw DatagramException('$error');
    }
  }

  @override
  void close() {
    _socket?.close();
    _socket = null;
  }
}
