import 'package:flutter/services.dart';
import 'package:record/record.dart';

import '../core/ports/mic_source.dart';
import '../core/protocol/protocol_constants.dart';

class RecordMicSource implements MicSource {
  RecordMicSource();

  final _recorder = AudioRecorder();

  @override
  Future<MicStream> start() async {
    if (!await _recorder.hasPermission(request: false)) {
      throw const MicException(MicFailure.denied);
    }
    var rate = AudioFormat.microphoneRate;
    MicStream? running;
    await _recorder.setOnConfigChanged((config) {
      rate = config.sampleRate;
      running?.sampleRate = rate;
    });
    try {
      final chunks = await _recorder.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: AudioFormat.microphoneRate,
          numChannels: 1,
        ),
      );
      return running = MicStream(sampleRate: rate, chunks: chunks);
    } on PlatformException catch (error) {
      throw MicException(MicFailure.busy, '$error');
    }
  }

  @override
  Future<void> stop() async {
    await _recorder.stop();
    // Gives the speaker back to other apps, only iOS needs this.
    await _recorder.ios?.setAudioSessionActive(false);
  }
}
