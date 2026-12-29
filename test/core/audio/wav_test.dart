import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/audio/pcm.dart';
import 'package:yapwheel/core/audio/wav.dart';
import 'package:yapwheel/core/protocol/protocol_constants.dart';

/// Builds a WAV file by hand, independent of the app's own writer.
Uint8List wav({
  int format = 1,
  int bits = 16,
  int channels = 1,
  int rate = 44100,
  double seconds = .5,
  double amplitude = .25,
  bool extensible = false,
  bool extraChunk = false,
  int? claimedSize,
}) {
  final frames = (rate * seconds).round(), width = bits ~/ 8;
  final body = ByteData(frames * width * channels);
  for (var i = 0; i < frames; i++) {
    final value = amplitude * sin(2 * pi * 500 * i / rate);
    for (var c = 0; c < channels; c++) {
      final at = (i * channels + c) * width;
      switch ((format, bits)) {
        case (3, 32):
          body.setFloat32(at, value, Endian.little);
        case (3, 64):
          body.setFloat64(at, value, Endian.little);
        case (_, 8):
          body.setUint8(at, 128 + (value * 127).round());
        case (_, 16):
          body.setInt16(at, (value * 32767).round(), Endian.little);
        case (_, 24):
          final sample = (value * 8388607).round();
          body
            ..setUint8(at, sample & 255)
            ..setUint8(at + 1, sample >> 8 & 255)
            ..setUint8(at + 2, sample >> 16 & 255);
        case (_, 32):
          body.setInt32(at, (value * 2147483647).round(), Endian.little);
      }
    }
  }
  List<int> le(int value, int bytes) => [
    for (var i = 0; i < bytes; i++) value >> (8 * i) & 255,
  ];
  final fmt = [
    ...le(extensible ? 0xfffe : format, 2),
    ...le(channels, 2),
    ...le(rate, 4),
    ...le(rate * channels * width, 4),
    ...le(channels * width, 2),
    ...le(bits, 2),
    if (extensible) ...[...le(22, 2), ...le(bits, 2), ...le(3, 4)],
    if (extensible) ...[...le(format, 2), ...List.filled(14, 0)],
  ];
  return Uint8List.fromList([
    ...'RIFF'.codeUnits,
    ...le(0, 4),
    ...'WAVEfmt '.codeUnits,
    ...le(fmt.length, 4),
    ...fmt,
    if (extraChunk) ...['L', 'I', 'S', 'T'].map((c) => c.codeUnitAt(0)),
    if (extraChunk) ...[...le(3, 4), 1, 2, 3, 0],
    ...'data'.codeUnits,
    ...le(claimedSize ?? body.lengthInBytes, 4),
    ...body.buffer.asUint8List(),
  ]);
}

void main() {
  void expectGood(Uint8List file, {double seconds = .5}) {
    final samples = decodePcm16(importWav(file));
    expect(samples.length, closeTo(11025 * seconds, 3));
    final peak = samples.fold(0.0, (peak, value) => max(peak, value.abs()));
    expect(peak, closeTo(29204, 2), reason: '-1 dBFS');
    var crossings = 0;
    for (var i = 1; i < samples.length; i++) {
      if (samples[i - 1] < 0 && samples[i] >= 0) crossings++;
    }
    expect(crossings, closeTo(500 * seconds, 6));
  }

  Matcher fails(WavProblem problem) => throwsA(
    isA<WavException>()
        .having((error) => error.problem, 'problem', problem)
        .having((error) => '$error', 'text', contains(problem.name)),
  );

  for (final (format, bits) in [
    (1, 8),
    (1, 16),
    (1, 24),
    (1, 32),
    (3, 32),
    (3, 64),
  ]) {
    for (final channels in [1, 2]) {
      test('format $format, $bits bit, $channels channels', () {
        expectGood(wav(format: format, bits: bits, channels: channels));
      });
    }
  }

  for (final rate in [8000, 11025, 22050, 48000, 96000]) {
    test('$rate Hz', () => expectGood(wav(rate: rate)));
  }

  test('extensible header, extra chunks, wrong size', () {
    expectGood(wav(extensible: true, extraChunk: true));
    expectGood(wav(claimedSize: 0xffffffff));
  });

  test('too loud and too quiet both end at -1 dBFS', () {
    expectGood(wav(format: 3, bits: 32, amplitude: 3));
    expectGood(wav(amplitude: .01));
  });

  test('files that are no WAV, also with a wrong ending', () {
    final mp3 = Uint8List.fromList([...'ID3'.codeUnits, ...List.filled(99, 4)]);
    expect(() => importWav(mp3), fails(WavProblem.notWav));
    expect(() => importWav(Uint8List(0)), fails(WavProblem.notWav));
  });

  test('unsupported kinds', () {
    for (final file in [
      wav(format: 2),
      wav(format: 85),
      wav(channels: 3),
      wav(rate: 7999),
      wav(rate: 96001, seconds: .1),
    ]) {
      expect(() => importWav(file), fails(WavProblem.unsupported));
    }
  });

  test('broken header', () {
    final good = wav();
    expect(() => importWav(good.sublist(0, 30)), fails(WavProblem.broken));
    expect(() => importWav(good.sublist(0, 12)), fails(WavProblem.broken));
    final withoutFormat = Uint8List.fromList([
      ...good.take(12),
      ...good.skip(36),
    ]);
    expect(() => importWav(withoutFormat), fails(WavProblem.broken));
  });

  test('nothing to hear', () {
    expect(() => importWav(wav(seconds: 0)), fails(WavProblem.empty));
    expect(() => importWav(wav(amplitude: 0)), fails(WavProblem.empty));
  });

  test('60 seconds are fine, more is not', () {
    expectGood(wav(rate: 8000, seconds: 60), seconds: 60);
    expect(
      () => importWav(wav(rate: 8000, seconds: 60.1)),
      fails(WavProblem.tooLong),
    );
    expect(
      () => importWav(Uint8List(SoundLimits.maxImportBytes + 1)),
      fails(WavProblem.tooBig),
    );
  });

  test('own files survive writing and reading', () {
    final pcm = encodePcm16([1, -2, 3000]);
    final file = writeWav(pcm);
    expect(readOwnWav(file), pcm);
    expect(String.fromCharCodes(file.take(4)), 'RIFF');
    expect(ByteData.sublistView(file).getUint32(24, Endian.little), 11025);
    expect(decodePcm16(importWav(file)), hasLength(3));
    expect(() => readOwnWav(Uint8List(44)), fails(WavProblem.broken));
  });
}
