import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import '../../core/ports/control_transport.dart';

class TcpControlTransport implements ControlTransport {
  static ControlTransport create() => TcpControlTransport();

  // ignore: close_sinks - close() below ends it, the lint misses destroy()
  Socket? _socket;

  @override
  Future<void> open(String host, int port, Duration timeout) async {
    try {
      _socket = await Socket.connect(host, port, timeout: timeout);
      _socket!.setOption(SocketOption.tcpNoDelay, true);
      // Write errors surface here. The incoming stream reports the end.
      unawaited(_socket!.done.then((_) {}, onError: (Object _) {}));
    } on SocketException catch (error) {
      throw LinkException(classifySocketError(error), '$error');
    }
  }

  @override
  Stream<Uint8List> get incoming => _socket!.handleError(
    (Object error) => throw LinkException(LinkFailureKind.closed, '$error'),
  );

  @override
  void send(Uint8List packet) {
    try {
      _socket!.add(packet);
    } on Object catch (error) {
      throw LinkException(LinkFailureKind.closed, '$error');
    }
  }

  @override
  Future<void> close() async {
    final socket = _socket;
    _socket = null;
    if (socket == null) return;
    const patience = Duration(milliseconds: 300);
    try {
      await socket.flush().timeout(patience);
      await socket.close().timeout(patience);
    } on Object {
      // The robot is gone already, there is nothing left to deliver.
    } finally {
      socket.destroy();
    }
  }
}

/// Error numbers of Android (Linux) and iOS (Darwin).
LinkFailureKind classifySocketError(SocketException error) {
  final code = error.osError?.errorCode;
  return switch (code) {
    null => LinkFailureKind.timeout,
    60 || 110 => LinkFailureKind.timeout,
    61 || 111 => LinkFailureKind.refused,
    50 || 51 || 64 || 65 || 100 || 101 || 113 => LinkFailureKind.unreachable,
    1 || 13 => LinkFailureKind.permission,
    _ => LinkFailureKind.other,
  };
}
