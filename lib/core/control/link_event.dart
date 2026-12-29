import 'dart:typed_data';

import '../ports/control_transport.dart';

enum LockReason {
  /// SAFE-2: the robot is silent.
  statusMissing,

  /// SAFE-3: the user interface hangs.
  heartbeatMissing,
}

/// Something the control side reports. Can travel between isolates.
sealed class LinkEvent {
  const LinkEvent(this.attempt);

  /// The connection attempt it belongs to, so late events can be ignored.
  final int attempt;
}

/// TCP stands, driving is still locked.
class LinkOpened extends LinkEvent {
  const LinkOpened(super.attempt);
}

class LinkStatus extends LinkEvent {
  const LinkStatus(super.attempt, this.bytes);

  final Uint8List bytes;
}

/// Driving is allowed.
class LinkUnlocked extends LinkEvent {
  const LinkUnlocked(super.attempt);
}

class LinkLocked extends LinkEvent {
  const LinkLocked(super.attempt, this.reason);

  final LockReason reason;
}

/// A packet left the app.
class LinkSent extends LinkEvent {
  const LinkSent(super.attempt, this.bytes);

  final Uint8List bytes;
}

/// Opening failed, the connection broke, or it was closed on request.
class LinkClosed extends LinkEvent {
  const LinkClosed(super.attempt, this.error);

  /// Null when closed on request.
  final LinkException? error;
}
