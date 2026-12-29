import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../core/ports/permission_gate.dart';
import '../core/ports/tilt_source.dart';

const _channel = MethodChannel('yapwheel/device');

/// Microphone permission. Own code because no plugin in use can tell "denied"
/// from "blocked".
class ChannelPermissionGate implements PermissionGate {
  const ChannelPermissionGate();

  @override
  Future<PermissionResult> microphone() => _ask('microphone');

  @override
  Future<PermissionResult> requestMicrophone() => _ask('requestMicrophone');

  @override
  Future<void> openAppSettings() => _channel.invokeMethod('openAppSettings');

  Future<PermissionResult> _ask(String method) async {
    final result = await _channel.invokeMethod<String>(method);
    return PermissionResult.values.asNameMap()[result] ??
        PermissionResult.denied;
  }
}

class SensorTiltSource implements TiltSource {
  const SensorTiltSource();

  @override
  Stream<TiltReading> get readings =>
      accelerometerEventStream(samplingPeriod: SensorInterval.gameInterval)
          .map((event) => TiltReading(event.x, event.y, event.z));

  @override
  Future<int> quarterTurns() async =>
      await _channel.invokeMethod<int>('quarterTurns') ?? 0;
}
