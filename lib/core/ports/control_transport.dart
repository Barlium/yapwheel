import 'dart:typed_data';

/// Why there is no connection. The user interface picks its help from this.
enum LinkFailureKind {
  timeout,
  refused,

  /// No route: wrong Wi-Fi, no network.
  unreachable,

  /// The system does not let the app into the local network.
  permission,

  /// The robot closed a working connection.
  closed,
  other,
}

class LinkException implements Exception {
  const LinkException(this.kind, [this.detail = '']);

  final LinkFailureKind kind;

  /// Raw system text, only for Diagnostics.
  final String detail;

  @override
  String toString() => 'LinkException(${kind.name}): $detail';
}

/// The TCP connection to the robot. One object per connection.
abstract interface class ControlTransport {
  /// Completes when connected, throws a [LinkException] otherwise.
  Future<void> open(String host, int port, Duration timeout);

  /// Ends when the robot closes the connection.
  Stream<Uint8List> get incoming;

  /// Throws a [LinkException] when the connection is gone.
  void send(Uint8List packet);

  /// Delivers what was sent, then closes. Never throws.
  Future<void> close();
}

typedef ControlTransportFactory = ControlTransport Function();
