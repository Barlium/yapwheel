import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/protocol/host_rule.dart';
import 'package:yapwheel/data/app_settings.dart';
import 'package:yapwheel/data/settings_repository.dart';

import '../support/fake_platform.dart';

void main() {
  Future<AppSettings> loaded(Map<String, Object?> stored) async {
    final repository = SettingsRepository(FakeSettingsStore(stored));
    await repository.load();
    return repository.value;
  }

  test('F-20 defaults', () async {
    final settings = await loaded({});
    expect(settings.toStored(), {
      'host': '192.168.10.123',
      'strength': 6,
      'strengthLimit': 31,
      'talkLevel': 40,
      'clipLevel': 40,
      'leftHanded': false,
      'invertThrottle': false,
      'invertSteering': false,
      'haptics': true,
      'autoConnect': true,
      'fillScreen': true,
      'look': 'clear',
      'locale': 'system',
    });
    expect(settings.controlMode(), ControlMode.joystick);
    expect(settings.controlMode(screenReader: true), ControlMode.arrows);
  });

  test('F-20 everything survives saving and loading', () async {
    final store = FakeSettingsStore();
    const changed = AppSettings(
      host: 'robot.local',
      strength: 9,
      strengthLimit: 12,
      talkLevel: 70,
      clipLevel: 100,
      chosenMode: ControlMode.tilt,
      leftHanded: true,
      invertThrottle: true,
      invertSteering: true,
      haptics: false,
      autoConnect: false,
      fillScreen: false,
      look: LookChoice.comic,
      language: LanguageChoice.en,
    );
    await SettingsRepository(store).update(changed);
    expect((await loaded(store.values)).toStored(), changed.toStored());
  });

  test('F-21 wrong stored values become the default', () async {
    final settings = await loaded({
      'host': 'http://bad host',
      'strength': 'fast',
      'strengthLimit': 32,
      'talkLevel': 45,
      'clipLevel': 0,
      'controlMode': 'telepathy',
      'leftHanded': 'yes',
      'haptics': null,
      'look': 'shiny',
      'locale': 7,
    });
    expect(settings.toStored(), const AppSettings().toStored());
    expect((await loaded({'strength': 0})).strength, 6);
    expect((await loaded({'strength': 1 << 40})).strength, 6);
  });

  test('N-15 the look is saved, everything unknown is clear', () async {
    for (final look in LookChoice.values) {
      final store = FakeSettingsStore();
      await SettingsRepository(store).update(AppSettings(look: look));
      expect((await loaded(store.values)).look, look);
    }
    expect((await loaded({'look': 'comic'})).look, LookChoice.comic);
    for (final wrong in ['Comic', '', 1, true, null]) {
      expect((await loaded({'look': wrong})).look, LookChoice.clear);
    }
  });

  test('N-07 the speed never exceeds the limit', () async {
    final settings = await loaded({'strength': 20, 'strengthLimit': 8});
    expect(settings.strength, 8);
    expect(settings.copyWith(strength: 31).strength, 8);
    expect(settings.copyWith(strengthLimit: 3).strength, 3);
  });

  test('saves only what changed, survives a full device', () async {
    final store = FakeSettingsStore();
    final repository = SettingsRepository(store);
    await repository.update(repository.value.copyWith(strength: 7));
    expect(store.writes, ['strength']);
    store.fails = true;
    await repository.update(repository.value.copyWith(strength: 8));
    expect(repository.value.strength, 8);
    expect(repository.lastError, contains('full: true'));
    await repository.load();
    expect(repository.value.strength, 8);
  });

  test('F-02 host rule of the original', () {
    expect(checkHost(''), HostProblem.empty);
    for (final bad in ['a/b', 'a:1', 'a b', 'a\tb', 'a\nb', 'a\r', '::1']) {
      expect(checkHost(bad), HostProblem.invalid, reason: bad);
    }
    for (final good in ['192.168.10.123', 'robot.local', 'x']) {
      expect(checkHost(good), isNull);
    }
  });
}
