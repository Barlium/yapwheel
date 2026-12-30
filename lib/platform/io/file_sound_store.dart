import 'dart:io';
import 'dart:typed_data';

import '../../core/ports/stores.dart';

/// ENOSPC, the same number on Android and iOS.
const _noSpace = 28;

/// Turns file system errors of [action] into a [StorageException].
Future<T> guardStorage<T>(Future<T> Function() action) async {
  try {
    return await action();
  } on FileSystemException catch (error) {
    throw StorageException(
      full: error.osError?.errorCode == _noSpace,
      detail: '$error',
    );
  }
}

class FileSoundStore implements SoundStore {
  FileSoundStore(this._folder);

  final Future<Directory> Function() _folder;

  @override
  Future<String?> readIndex() => guardStorage(() async {
    final file = await _file('index.json');
    return file.existsSync() ? await file.readAsString() : null;
  });

  @override
  Future<void> writeIndex(String json) => guardStorage(() async {
    // A crash while writing must not cost all sounds.
    final next = await _file('index.next');
    await next.writeAsString(json, flush: true);
    await next.rename((await _file('index.json')).path);
  });

  @override
  Future<Uint8List> read(String id) =>
      guardStorage(() async => (await _file('$id.wav')).readAsBytes());

  @override
  Future<void> write(String id, Uint8List wav) =>
      guardStorage(() async => (await _file('$id.wav')).writeAsBytes(wav));

  @override
  Future<void> delete(String id) =>
      guardStorage(() async => (await _file('$id.wav')).delete());

  Future<File> _file(String name) async {
    final folder = Directory('${(await _folder()).path}/sounds');
    await folder.create(recursive: true);
    return File('${folder.path}/$name');
  }
}
