import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/audio/resampler.dart';

void main() {
  List<double> tone(double frequency, int rate, {double seconds = 1}) => [
    for (var i = 0; i < rate * seconds; i++)
      10000 * sin(2 * pi * frequency * i / rate),
  ];

  /// Without the fade-in and fade-out of the filter.
  double level(List<double> samples) {
    final middle = samples.sublist(400, samples.length - 400);
    return sqrt(
      middle.map((v) => v * v).reduce((a, b) => a + b) / middle.length,
    );
  }

  double decibel(List<double> output) => 20 * log(level(output) / 7071) / ln10;

  for (final rate in [44100, 48000, 16000, 96000]) {
    test('$rate Hz: 1 kHz stays, the length is right', () {
      final output = Resampler(rate).process(tone(1000, rate));
      expect(decibel(output), closeTo(0, .3));
      expect(output.length, closeTo(11025, 30));
    });

    test('$rate Hz: the pitch stays the same', () {
      final output = Resampler(rate).process(tone(1000, rate));
      var crossings = 0;
      for (var i = 1; i < output.length; i++) {
        if (output[i - 1] < 0 && output[i] >= 0) crossings++;
      }
      expect(crossings, closeTo(1000, 4));
    });
  }

  for (final rate in [44100, 48000]) {
    test('$rate Hz: 8 kHz is at least 30 dB quieter', () {
      final output = Resampler(rate).process(tone(8000, rate));
      expect(decibel(output), lessThan(-30));
    });
  }

  test('8 kHz input is raised without a wrong tone', () {
    final output = Resampler(8000).process(tone(1000, 8000));
    expect(decibel(output), closeTo(0, .3));
    expect(output.length, closeTo(11025, 40));
  });

  test('the same rate passes through', () {
    final input = tone(1000, 11025);
    expect(decibel(Resampler(11025).process(input)), closeTo(0, .3));
  });

  for (final rate in [44100, 48000]) {
    test('$rate Hz: block borders leave no trace', () {
      final input = tone(700, rate);
      final whole = Resampler(rate).process(input);
      final random = Random(5);
      final pieces = Resampler(rate);
      final output = <double>[];
      for (var i = 0; i < input.length;) {
        final end = min(input.length, i + random.nextInt(700));
        output.addAll(pieces.process(input.sublist(i, end)));
        i = end;
      }
      expect(output.length, whole.length);
      for (var i = 0; i < whole.length; i++) {
        expect(output[i], closeTo(whole[i], 1e-6));
      }
    });
  }

  test('finish delivers the end', () {
    final resampler = Resampler(44100);
    final count =
        resampler.process(tone(500, 44100)).length + resampler.finish().length;
    expect(count, closeTo(11025, 1));
  });
}
