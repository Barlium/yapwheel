import 'dart:async';

import 'package:flutter/services.dart';

import '../core/ports/network_binder.dart';

/// Android: keeps the app's traffic on the Wi-Fi without internet.
class ChannelNetworkBinder implements NetworkBinder {
  ChannelNetworkBinder() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'lost') _lost.add(null);
    });
  }

  static const _channel = MethodChannel('yapwheel/network');

  final _lost = StreamController<void>.broadcast();

  @override
  Stream<void> get lost => _lost.stream;

  @override
  Future<BindResult> bind(Duration timeout) async {
    try {
      final result = await _channel.invokeMethod<String>('bind', {
        'timeoutMs': timeout.inMilliseconds,
      });
      return BindResult.values.asNameMap()[result] ?? BindResult.failed;
    } on PlatformException {
      return BindResult.failed;
    }
  }

  @override
  Future<void> release() => _channel.invokeMethod('release');

  @override
  Future<bool> openWifiSettings() async =>
      await _channel.invokeMethod<bool>('openWifiSettings') ?? false;
}

/// iOS routes local addresses through the Wi-Fi by itself and forbids opening
/// its settings.
class SystemNetworkBinder implements NetworkBinder {
  const SystemNetworkBinder();

  @override
  Stream<void> get lost => const Stream.empty();

  @override
  Future<BindResult> bind(Duration timeout) async => BindResult.bound;

  @override
  Future<void> release() async {}

  @override
  Future<bool> openWifiSettings() async => false;
}
