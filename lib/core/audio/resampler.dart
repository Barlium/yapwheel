import 'dart:math';
import 'dart:typed_data';

import '../protocol/protocol_constants.dart';

/// Converts any sample rate to the robot's 11,025 Hz.
///
/// A windowed-sinc low-pass removes everything the lower rate cannot carry;
/// otherwise high tones would come back as wrong low ones. The state stays
/// between blocks, so there is no click at their borders.
class Resampler {
  Resampler(this.inputRate) {
    final divisor = inputRate.gcd(AudioFormat.sampleRate);
    _steps = AudioFormat.sampleRate ~/ divisor;
    _advance = inputRate ~/ divisor;
    final lowerRate = min(inputRate, AudioFormat.sampleRate);
    _cutoff = _cutoffShare * lowerRate / inputRate;
    _half = (_zeroCrossings / (2 * _cutoff)).ceil();
    // Silence before the first sample, so its filter window is complete.
    _history = Float64List(_half);
  }

  /// 5 kHz at 11,025 Hz.
  static const _cutoffShare = 5000 / AudioFormat.sampleRate;

  /// Half length of the filter. Gives 129 taps at 44,100 Hz.
  static const _zeroCrossings = 14.5;

  final int inputRate;
  late final int _steps;
  late final int _advance;
  late final double _cutoff;
  late final int _half;

  /// One filter per position between two input samples.
  final _filters = <int, Float64List>{};
  late Float64List _history;

  /// Next output position, relative to the first sample of [_history], as
  /// whole samples and `_phase / _steps`.
  late int _center = _half;
  int _phase = 0;

  Float64List process(List<double> input) {
    final samples = Float64List(_history.length + input.length)
      ..setAll(0, _history)
      ..setAll(_history.length, input);
    final output = <double>[];
    while (_center + _half < samples.length) {
      final filter = _filters[_phase] ??= _createFilter(_phase / _steps);
      final start = _center - _half;
      var sum = 0.0;
      for (var i = 0; i < filter.length; i++) {
        sum += filter[i] * samples[start + i];
      }
      output.add(sum);
      _phase += _advance;
      _center += _phase ~/ _steps;
      _phase %= _steps;
    }
    final used = min(_center - _half, samples.length);
    _history = samples.sublist(used);
    _center -= used;
    return Float64List.fromList(output);
  }

  /// The last samples that still wait for their filter window.
  Float64List finish() => process(Float64List(_half));

  Float64List _createFilter(double fraction) {
    final filter = Float64List(2 * _half + 1);
    var sum = 0.0;
    for (var i = 0; i < filter.length; i++) {
      final x = i - _half - fraction;
      final angle = 2 * pi * _cutoff * x;
      final sinc = x == 0 ? 1.0 : sin(angle) / angle;
      final window = .54 + .46 * cos(pi * x / (_half + 1));
      sum += filter[i] = sinc * window;
    }
    for (var i = 0; i < filter.length; i++) {
      filter[i] /= sum;
    }
    return filter;
  }
}
