import 'dart:async';

import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../core/ports/gateways.dart';

class SystemHaptics implements Haptics {
  const SystemHaptics();

  @override
  void light() => unawaited(HapticFeedback.lightImpact());

  @override
  void medium() => unawaited(HapticFeedback.mediumImpact());

  @override
  void warning() => unawaited(HapticFeedback.warningNotification());
}

class SystemWakeLock implements WakeLock {
  const SystemWakeLock();

  @override
  Future<void> enable() => WakelockPlus.enable();

  @override
  Future<void> disable() => WakelockPlus.disable();
}

class SystemScreenMode implements ScreenMode {
  const SystemScreenMode();

  @override
  Future<void> immersive({required bool enabled}) =>
      SystemChrome.setEnabledSystemUIMode(
        enabled ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
      );
}
