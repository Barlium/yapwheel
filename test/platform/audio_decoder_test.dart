import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/audio/import_run.dart';
import 'package:yapwheel/core/audio/wav.dart';
import 'package:yapwheel/core/ports/stores.dart';
import 'package:yapwheel/platform/io/channel_audio_decoder.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const channel = MethodChannel('yapwheel/decoder');
  const limit = Duration(seconds: 60);
  final file = Uint8List.fromList([1, 2, 3]);
  late Directory folder;
  late ChannelAudioDecoder decoder;

  void phone(Future<Object?> Function(MethodCall call) answer) =>
      messenger.setMockMethodCallHandler(channel, answer);

  setUp(() {
    folder = Directory.systemTemp.createTempSync('decoder_test');
    decoder = ChannelAudioDecoder(() async => folder);
  });
  tearDown(() {
    // The copy is always gone, however it ended.
    expect(folder.listSync(), isEmpty);
    folder.deleteSync();
  });

  test('hands over a copy, reports, and returns a WAV', () async {
    final run = ImportRun('x');
    phone((call) async {
      expect(call.method, 'decode');
      final {'id': id, 'path': path, 'maxMs': maxMs} = call.arguments as Map;
      expect(File(path as String).readAsBytesSync(), file);
      expect(maxMs, 60000);
      await messenger.handlePlatformMessage(
        channel.name,
        const StandardMethodCodec().encodeMethodCall(
          MethodCall('progress', {'id': id, 'share': .5}),
        ),
        (_) {},
      );
      return {
        'rate': 22050,
        'pcm': Uint8List.fromList([1, 2, 3, 4]),
      };
    });
    final wav = await decoder.decode(file, run, limit: limit);
    expect(wav, writeWav(Uint8List.fromList([1, 2, 3, 4]), rate: 22050));
    expect(run.percent, 50);
  });

  test('failures of the phone become own problems', () async {
    for (final (code, problem) in [
      ('unsupported', WavProblem.unsupported),
      ('tooLong', WavProblem.tooLong),
      ('nonsense', WavProblem.broken),
    ]) {
      phone((_) async => throw PlatformException(code: code));
      await expectLater(
        decoder.decode(file, ImportRun('x'), limit: limit),
        throwsA(isA<WavException>().having((e) => e.problem, code, problem)),
      );
    }
  });

  test('stopping reaches the phone', () async {
    final run = ImportRun('x');
    final answer = Completer<Object?>();
    phone((call) async {
      if (call.method == 'decode') {
        run.cancel();
        return answer.future;
      }
      expect(call.method, 'cancel');
      answer.complete();
      return null;
    });
    await expectLater(
      decoder.decode(file, run, limit: limit),
      throwsA(isA<ImportCancelled>()),
    );
    expect(answer.isCompleted, isTrue);
    phone((_) async => fail('already stopped'));
    await expectLater(
      decoder.decode(file, ImportRun('x')..cancel(), limit: limit),
      throwsA(isA<ImportCancelled>()),
    );
  });

  test('a copy that cannot be written is a storage problem', () async {
    final broken = ChannelAudioDecoder(
      () async => Directory('${folder.path}/missing'),
    );
    await expectLater(
      broken.decode(file, ImportRun('x'), limit: limit),
      throwsA(isA<StorageException>()),
    );
  });
}
