import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/ports/network_binder.dart';
import 'package:yapwheel/core/ports/permission_gate.dart';
import 'package:yapwheel/platform/device_channel.dart';
import 'package:yapwheel/platform/network_channel.dart';
import 'package:yapwheel/platform/phone_feedback.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = binding.defaultBinaryMessenger;
  final calls = <(String, Object?)>[];

  /// Answers with [answer], or throws it when it is an exception.
  void answer(String channel, Object? answer) {
    messenger.setMockMethodCallHandler(MethodChannel(channel), (call) async {
      calls.add((call.method, call.arguments));
      if (answer is Exception) throw answer;
      return answer;
    });
  }

  setUp(calls.clear);

  group('yapwheel/network', () {
    const channel = 'yapwheel/network';

    test('bind passes the time limit and reads every answer', () async {
      final binder = ChannelNetworkBinder();
      final results = {
        'bound': BindResult.bound,
        'timeout': BindResult.timeout,
        'failed': BindResult.failed,
        'nonsense': BindResult.failed,
        PlatformException(code: 'x'): BindResult.failed,
      };
      for (final MapEntry(:key, :value) in results.entries) {
        answer(channel, key);
        expect(await binder.bind(const Duration(seconds: 5)), value);
        expect(calls.last.$1, 'bind');
        expect(calls.last.$2, {'timeoutMs': 5000});
      }
    });

    test('release, settings and the lost Wi-Fi', () async {
      final binder = ChannelNetworkBinder();
      answer(channel, null);
      await binder.release();
      expect(calls.single.$1, 'release');
      expect(await binder.openWifiSettings(), isFalse);
      answer(channel, true);
      expect(await binder.openWifiSettings(), isTrue);
      expect(calls.last.$1, 'openWifiSettings');

      final lost = expectLater(binder.lost, emits(null));
      await messenger.handlePlatformMessage(
        channel,
        const StandardMethodCodec().encodeMethodCall(const MethodCall('lost')),
        (_) {},
      );
      await lost;
    });
  });

  test('iOS needs no binding and cannot open the settings', () async {
    const binder = SystemNetworkBinder();
    expect(await binder.bind(Duration.zero), BindResult.bound);
    expect(await binder.openWifiSettings(), isFalse);
    expect(await binder.lost.isEmpty, isTrue);
  });

  test('yapwheel/device: microphone, settings, rotation', () async {
    const gate = ChannelPermissionGate();
    for (final result in PermissionResult.values) {
      answer('yapwheel/device', result.name);
      expect(await gate.microphone(), result);
      expect(await gate.requestMicrophone(), result);
    }
    answer('yapwheel/device', 'nonsense');
    expect(await gate.microphone(), PermissionResult.denied);
    answer('yapwheel/device', 3);
    expect(await const SensorTiltSource().quarterTurns(), 3);
    answer('yapwheel/device', null);
    await gate.openAppSettings();
    expect(calls.map((call) => call.$1).toSet(), {
      'microphone',
      'requestMicrophone',
      'quarterTurns',
      'openAppSettings',
    });
  });

  test('vibration and immersive mode reach the system', () async {
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      calls.add((call.method, call.arguments));
      return null;
    });
    const SystemHaptics()
      ..light()
      ..medium()
      ..warning();
    await const SystemScreenMode().immersive(enabled: true);
    await const SystemScreenMode().immersive(enabled: false);
    expect(calls, [
      ('HapticFeedback.vibrate', 'HapticFeedbackType.lightImpact'),
      ('HapticFeedback.vibrate', 'HapticFeedbackType.mediumImpact'),
      ('HapticFeedback.vibrate', 'HapticFeedbackType.warningNotification'),
      ('SystemChrome.setEnabledSystemUIMode', 'SystemUiMode.immersiveSticky'),
      ('SystemChrome.setEnabledSystemUIMode', 'SystemUiMode.edgeToEdge'),
    ]);
  });
}
