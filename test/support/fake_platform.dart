import 'dart:async';

import 'package:yapwheel/core/ports/network_binder.dart';
import 'package:yapwheel/core/ports/tilt_source.dart';

class FakeNetworkBinder implements NetworkBinder {
  BindResult result = BindResult.bound;
  bool canOpenSettings = true;

  /// Set to keep [bind] waiting.
  Completer<BindResult>? pending;
  final timeouts = <Duration>[];
  int released = 0;
  int settingsOpened = 0;
  final _lost = StreamController<void>.broadcast(sync: true);

  void loseWifi() => _lost.add(null);

  @override
  Future<BindResult> bind(Duration timeout) async {
    timeouts.add(timeout);
    return pending?.future ?? result;
  }

  @override
  Stream<void> get lost => _lost.stream;

  @override
  Future<void> release() async => released++;

  @override
  Future<bool> openWifiSettings() async {
    settingsOpened++;
    return canOpenSettings;
  }
}

class FakeTiltSource implements TiltSource {
  final _readings = StreamController<TiltReading>.broadcast(sync: true);
  bool missing = false;
  int turns = 0;

  bool get isListening => _readings.hasListener;

  void tilt(TiltReading reading) => _readings.add(reading);

  @override
  Stream<TiltReading> get readings =>
      missing ? Stream.error(StateError('no sensor')) : _readings.stream;

  @override
  Future<int> quarterTurns() async => turns;
}
