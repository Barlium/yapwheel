import 'dart:math';
import 'dart:typed_data';

import '../protocol/protocol_constants.dart';

/// Lowers the volume of 16-bit little endian samples. Rounds towards zero,
/// like the original program.
Uint8List scalePcm16(Uint8List pcm, int percent) {
  if (pcm.length.isOdd) throw ArgumentError('Expected 16-bit samples');
  RangeError.checkValueInInterval(percent, 0, 100, 'percent');
  final input = ByteData.sublistView(pcm);
  final output = ByteData(pcm.length);
  for (var i = 0; i < pcm.length; i += 2) {
    final sample = input.getInt16(i, Endian.little);
    output.setInt16(i, sample * percent ~/ 100, Endian.little);
  }
  return output.buffer.asUint8List();
}

/// 16-bit little endian to numbers of the same scale.
Float64List decodePcm16(Uint8List pcm) {
  final data = ByteData.sublistView(pcm);
  return Float64List.fromList([
    for (var i = 0; i + 1 < pcm.length; i += 2)
      data.getInt16(i, Endian.little).toDouble(),
  ]);
}

/// Rounds and limits to 16-bit little endian.
Uint8List encodePcm16(List<double> samples) {
  final data = ByteData(samples.length * 2);
  for (final (index, sample) in samples.indexed) {
    final value = sample.round().clamp(-32768, 32767);
    data.setInt16(index * 2, value, Endian.little);
  }
  return data.buffer.asUint8List();
}

/// Loudness from 0 to 1 for a level display.
double loudness(List<double> samples) {
  if (samples.isEmpty) return 0;
  final power = samples.fold(0.0, (sum, sample) => sum + sample * sample);
  final rms = sqrt(power / samples.length) / 32768;
  // Speech is far below full scale, the root spreads the quiet part.
  return min(1, sqrt(rms) * 1.6);
}

/// Collects samples until a packet is full.
class PacketBuilder {
  final _waiting = BytesBuilder(copy: false);

  /// Full packets of exactly 1280 bytes. The rest waits for the next call.
  List<Uint8List> add(Uint8List pcm) {
    _waiting.add(pcm);
    if (_waiting.length < AudioFormat.packetBytes) return const [];
    final all = _waiting.takeBytes();
    final full = all.length ~/ AudioFormat.packetBytes;
    final end = full * AudioFormat.packetBytes;
    _waiting.add(Uint8List.sublistView(all, end));
    return [
      for (var i = 0; i < end; i += AudioFormat.packetBytes)
        Uint8List.sublistView(all, i, i + AudioFormat.packetBytes),
    ];
  }
}

/// A whole sound as packets, the last one filled up with silence.
List<Uint8List> packetsOf(Uint8List pcm) {
  const size = AudioFormat.packetBytes;
  return [
    for (var i = 0; i < pcm.length; i += size)
      i + size <= pcm.length
          ? Uint8List.sublistView(pcm, i, i + size)
          : (Uint8List(size)..setAll(0, Uint8List.sublistView(pcm, i))),
  ];
}
