import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/ports/stores.dart';

class PreferencesStore implements SettingsStore {
  PreferencesStore();

  final _preferences = SharedPreferencesAsync();

  @override
  Future<Map<String, Object?>> load() => _guard(_preferences.getAll);

  @override
  Future<void> write(String key, Object value) => _guard(
    () => switch (value) {
      final bool value => _preferences.setBool(key, value),
      final int value => _preferences.setInt(key, value),
      final String value => _preferences.setString(key, value),
      _ => throw ArgumentError.value(value, key, 'Unsupported type'),
    },
  );

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on PlatformException catch (error) {
      throw StorageException(detail: '$error');
    }
  }
}
