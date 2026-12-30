import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:yapwheel/core/audio/import_run.dart';
import 'package:yapwheel/core/audio/pcm.dart';
import 'package:yapwheel/core/audio/wav.dart';
import 'package:yapwheel/platform/io/channel_audio_decoder.dart';
import 'package:yapwheel/session/wav_converter.dart';

import 'audio_samples.dart';

/// The real decoders of the phone. Needs no robot and no permission.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final decoder = ChannelAudioDecoder(getTemporaryDirectory);
  const limit = Duration(seconds: 60);
  Uint8List sample(String type) => base64Decode(audioSamples[type]!);

  Matcher failsWith(WavProblem problem) =>
      throwsA(isA<WavException>().having((e) => e.problem, '', problem));

  Future<void> expectTone(String type) async {
    final run = ImportRun(type)..startPart(.6);
    final wav = await decoder.decode(sample(type), run, limit: limit);
    expect(run.percent, inInclusiveRange(50, 60), reason: type);
    run.startPart(1);
    final samples = decodePcm16(await convertWavInIsolate(wav, run));
    expect(run.percent, 100);
    expect(samples.length / 11025, closeTo(1.5, .12), reason: type);
    // The middle second, without the edges.
    var crossings = 0;
    for (var i = 2500; i < 2500 + 11025; i++) {
      if (samples[i] < 0 && samples[i + 1] >= 0) crossings++;
    }
    expect(crossings, closeTo(440, 4), reason: type);
  }

  for (final type in ['mp3', 'm4a', 'flac', 'wav']) {
    testWidgets('decodes $type', (tester) => expectTone(type));
  }

  testWidgets('decodes ogg or says that it cannot', (tester) async {
    try {
      await expectTone('ogg');
    } on WavException catch (error) {
      // Not every iOS version knows it.
      expect(error.problem, WavProblem.unsupported);
    }
  });

  testWidgets('refuses other files and too long ones', (tester) async {
    for (final file in [
      Uint8List(0),
      Uint8List.fromList(utf8.encode('Just a text, no sound. ' * 50)),
    ]) {
      await expectLater(
        decoder.decode(file, ImportRun('x'), limit: limit),
        failsWith(WavProblem.unsupported),
      );
    }
    await expectLater(
      decoder.decode(
        sample('mp3'),
        ImportRun('x'),
        limit: const Duration(seconds: 1),
      ),
      failsWith(WavProblem.tooLong),
    );
  });

  testWidgets('damaged files end with a problem or a sound', (tester) async {
    for (final type in audioSamples.keys) {
      final file = sample(type);
      for (var i = file.length ~/ 3; i < file.length; i += 7) {
        file[i] = i & 255;
      }
      try {
        await decoder.decode(file, ImportRun(type), limit: limit);
      } on WavException catch (error) {
        expect(error.problem, isNot(WavProblem.tooLong), reason: type);
      }
    }
  });

  testWidgets('stops in the middle and works again', (tester) async {
    late final ImportRun run;
    run = ImportRun('x', onChange: () => run.cancel());
    await expectLater(
      run.unlessCancelled(decoder.decode(sample('mp3'), run, limit: limit)),
      throwsA(isA<ImportCancelled>()),
    );
    await expectTone('mp3');
  });
}
