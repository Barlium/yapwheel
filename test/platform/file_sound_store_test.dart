import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/ports/stores.dart';
import 'package:yapwheel/platform/io/file_sound_store.dart';

void main() {
  late Directory folder;
  late FileSoundStore store;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('sounds_test');
    store = FileSoundStore(() async => folder);
  });
  tearDown(() => folder.deleteSync(recursive: true));

  test('sounds and list survive, deleting removes the file', () async {
    expect(await store.readIndex(), isNull);
    await store.writeIndex('[1]');
    await store.writeIndex('[2]');
    expect(await store.readIndex(), '[2]');
    await store.write('5', Uint8List.fromList([1, 2]));
    expect(await store.read('5'), [1, 2]);
    await store.delete('5');
    expect(() => store.read('5'), throwsA(isA<StorageException>()));
  });

  test('a file system error becomes an own type', () async {
    final blocked = File('${folder.path}/file')..createSync();
    final broken = FileSoundStore(() async => Directory(blocked.path));
    await expectLater(
      broken.writeIndex(''),
      throwsA(isA<StorageException>().having((e) => e.full, 'full', isFalse)),
    );
  });
}
