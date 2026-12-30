import 'dart:math';
import 'dart:typed_data';

import '../protocol/protocol_constants.dart';
import 'pcm.dart';
import 'resampler.dart';

enum WavProblem { notWav, unsupported, broken, empty, tooLong, tooBig }

class WavException implements Exception {
  const WavException(this.problem);

  final WavProblem problem;

  @override
  String toString() => 'WavException(${problem.name})';
}

bool isWav(Uint8List file) =>
    file.length >= 12 &&
    String.fromCharCodes(file, 0, 4) == 'RIFF' &&
    String.fromCharCodes(file, 8, 12) == 'WAVE';

/// Turns a WAV file of the user into what the robot plays: 11,025 Hz, mono,
/// 16 bit, peaks at -1 dBFS. Throws a [WavException]. [onProgress] gets
/// the finished share.
Uint8List importWav(Uint8List file, {void Function(double share)? onProgress}) {
  if (file.length > SoundLimits.maxImportBytes) {
    throw const WavException(WavProblem.tooBig);
  }
  final (rate, samples) = _WavReader(file).read();
  final resampler = Resampler(rate);
  final converted = <double>[];
  for (var start = 0; start < samples.length; start += _block) {
    final end = min(start + _block, samples.length);
    converted.addAll(
      resampler.process(Float64List.sublistView(samples, start, end)),
    );
    onProgress?.call(end / samples.length);
  }
  converted.addAll(resampler.finish());
  final peak = converted.fold(0.0, (peak, value) => max(peak, value.abs()));
  if (peak < 1) throw const WavException(WavProblem.empty);
  final gain = 32767 * pow(10, -1 / 20) / peak;
  return encodePcm16([for (final value in converted) value * gain]);
}

/// Samples between two reports.
const _block = 32768;

const _headerBytes = 44;

/// A mono WAV file with 16 bit, usually in the robot's format.
Uint8List writeWav(Uint8List pcm, {int rate = AudioFormat.sampleRate}) {
  final file = Uint8List(_headerBytes + pcm.length)
    ..setAll(0, 'RIFF'.codeUnits)
    ..setAll(8, 'WAVEfmt '.codeUnits)
    ..setAll(36, 'data'.codeUnits)
    ..setAll(_headerBytes, pcm);
  ByteData.sublistView(file)
    ..setUint32(4, file.length - 8, Endian.little)
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, rate, Endian.little)
    ..setUint32(28, rate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little)
    ..setUint32(40, pcm.length, Endian.little);
  return file;
}

/// The samples of a file from [writeWav].
Uint8List readOwnWav(Uint8List file) {
  if (file.length <= _headerBytes || file.length.isOdd) {
    throw const WavException(WavProblem.broken);
  }
  return Uint8List.sublistView(file, _headerBytes);
}

class _WavReader {
  _WavReader(this._file) : _data = ByteData.sublistView(_file);

  static const _pcm = 1;
  static const _float = 3;
  static const _extensible = 0xfffe;

  final Uint8List _file;
  final ByteData _data;
  int _format = 0;
  int _channels = 0;
  int _rate = 0;
  int _bits = 0;

  /// Sample rate and mono samples in 16-bit scale.
  (int, Float64List) read() {
    if (!isWav(_file)) throw const WavException(WavProblem.notWav);
    var offset = 12;
    while (offset + 8 <= _file.length) {
      final tag = _tag(offset);
      final size = _data.getUint32(offset + 4, Endian.little);
      final body = offset + 8;
      if (tag == 'fmt ') _readFormat(body, size);
      if (tag == 'data') return (_rate, _readSamples(body, size));
      // Chunks always start at even positions.
      offset = body + size + (size & 1);
    }
    throw const WavException(WavProblem.broken);
  }

  String _tag(int offset) => String.fromCharCodes(_file, offset, offset + 4);

  void _readFormat(int offset, int size) {
    if (size < 16 || offset + size > _file.length) {
      throw const WavException(WavProblem.broken);
    }
    int word(int at) => _data.getUint16(offset + at, Endian.little);
    _format = word(0);
    _channels = word(2);
    _rate = _data.getUint32(offset + 4, Endian.little);
    _bits = word(14);
    if (_format == _extensible && size >= 26) _format = word(24);
    final isPcm = _format == _pcm && const [8, 16, 24, 32].contains(_bits);
    final isFloat = _format == _float && const [32, 64].contains(_bits);
    if (!(isPcm || isFloat) ||
        _channels < 1 ||
        _channels > 2 ||
        _rate < SoundLimits.minRate ||
        _rate > SoundLimits.maxRate) {
      throw const WavException(WavProblem.unsupported);
    }
  }

  Float64List _readSamples(int offset, int size) {
    if (_format == 0) throw const WavException(WavProblem.broken);
    final width = _bits ~/ 8;
    // Some programs write a wrong size, the end of the file always counts.
    final available = min(size, _file.length - offset);
    final frames = available ~/ (width * _channels);
    if (frames == 0) throw const WavException(WavProblem.empty);
    if (frames > _rate * SoundLimits.maxImport.inSeconds) {
      throw const WavException(WavProblem.tooLong);
    }
    final samples = Float64List(frames);
    for (var i = 0; i < frames; i++) {
      var sum = 0.0;
      for (var channel = 0; channel < _channels; channel++) {
        sum += _sample(offset + (i * _channels + channel) * width);
      }
      samples[i] = sum / _channels;
    }
    return samples;
  }

  double _sample(int at) {
    if (_format == _float) {
      final value = _bits == 32
          ? _data.getFloat32(at, Endian.little)
          : _data.getFloat64(at, Endian.little);
      return value.isFinite ? value * 32768 : 0;
    }
    return switch (_bits) {
      // Only 8 bit is unsigned.
      8 => (_data.getUint8(at) - 128) * 256.0,
      16 => _data.getInt16(at, Endian.little).toDouble(),
      24 =>
        (_data.getInt8(at + 2) << 16 | _data.getUint16(at, Endian.little)) /
            256,
      _ => _data.getInt32(at, Endian.little) / 65536,
    };
  }
}
