import 'dart:typed_data';

class StorageException implements Exception {
  const StorageException({this.full = false, this.detail = ''});

  /// The device has no space left.
  final bool full;
  final String detail;

  @override
  String toString() => 'StorageException(full: $full): $detail';
}

/// Raw key-value storage. Values may be missing or have any type.
abstract interface class SettingsStore {
  Future<Map<String, Object?>> load();

  Future<void> write(String key, Object value);
}

/// Files of the user's own sounds. All methods throw [StorageException].
abstract interface class SoundStore {
  /// Null when nothing was saved yet.
  Future<String?> readIndex();

  Future<void> writeIndex(String json);

  Future<Uint8List> read(String id);

  Future<void> write(String id, Uint8List wav);

  Future<void> delete(String id);
}
