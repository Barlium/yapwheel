import 'package:flutter/foundation.dart';

import '../core/ports/stores.dart';
import 'app_settings.dart';

/// Current settings. Every change is saved at once.
class SettingsRepository extends ValueNotifier<AppSettings> {
  SettingsRepository(this._store) : super(const AppSettings());

  final SettingsStore _store;

  /// Raw reason why saving failed, only for Diagnostics.
  String lastError = '';

  /// Keeps the defaults when nothing can be read.
  Future<void> load() async {
    try {
      value = AppSettings.fromStored(await _store.load());
    } on StorageException catch (error) {
      lastError = '$error';
    }
  }

  Future<void> update(AppSettings next) async {
    final before = value.toStored();
    value = next;
    try {
      for (final MapEntry(:key, :value) in next.toStored().entries) {
        if (before[key] != value) await _store.write(key, value);
      }
    } on StorageException catch (error) {
      // The change still counts until the app is closed.
      lastError = '$error';
    }
  }
}
