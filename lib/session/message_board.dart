import 'package:flutter/foundation.dart';

import '../core/ports/time.dart';

/// Short messages above the controls.
enum SessionMessage {
  tiltMissing,
  photoSaved,
  photoDenied,
  photoFull,
  photoFailed,
  micDenied,
  micBlocked,
  micBusy,
  micLost,
  audioSendFailed;

  /// Problems get the warning colour and stay longer.
  bool get isProblem => this != photoSaved;
}

/// Shows one [SessionMessage] for a moment.
class MessageBoard extends ValueNotifier<SessionMessage?> {
  MessageBoard(this._scheduler) : super(null);

  static const _short = Duration(milliseconds: 1600);
  static const _long = Duration(seconds: 5);

  final Scheduler _scheduler;
  ScheduledTask? _hide;

  void show(SessionMessage message) {
    _hide?.cancel();
    value = message;
    _hide = _scheduler.after(
      message.isProblem ? _long : _short,
      () => value = null,
    );
  }

  @override
  void dispose() {
    _hide?.cancel();
    super.dispose();
  }
}
