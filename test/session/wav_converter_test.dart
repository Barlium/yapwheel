import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/audio/import_run.dart';
import 'package:yapwheel/core/audio/pcm.dart';
import 'package:yapwheel/core/audio/wav.dart';
import 'package:yapwheel/session/wav_converter.dart';

void main() {
  final file = writeWav(
    encodePcm16(List.filled(44100 * 20, 9000)),
    rate: 44100,
  );

  test('converts like without an isolate and reports', () async {
    final run = ImportRun('x');
    expect(await convertWavInIsolate(file, run), importWav(file));
    expect(run.percent, 100);
  });

  test('passes problems on', () async {
    await expectLater(
      convertWavInIsolate(Uint8List(20), ImportRun('x')),
      throwsA(
        isA<WavException>().having((e) => e.problem, '', WavProblem.notWav),
      ),
    );
  });

  test('ends when the user stops, before and in the middle', () async {
    final early = ImportRun('x')..cancel();
    await expectLater(
      convertWavInIsolate(file, early),
      throwsA(isA<ImportCancelled>()),
    );
    late final ImportRun run;
    run = ImportRun('x', onChange: () => run.cancel());
    await expectLater(
      convertWavInIsolate(file, run),
      throwsA(isA<ImportCancelled>()),
    );
    expect(run.percent, inInclusiveRange(1, 50));
  });
}
