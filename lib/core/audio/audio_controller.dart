import 'dart:async';
import 'dart:typed_data';

import '../control/link_state.dart';
import '../ports/datagram_sink.dart';
import '../ports/mic_source.dart';
import '../ports/time.dart';
import 'clip_player.dart';
import 'mic_line.dart';
import 'packet_pacer.dart';
import 'pcm.dart';

enum AudioActivity { idle, talking, playing }

enum AudioProblem { micDenied, micBusy, micLost, sendFailed }

/// Everything that sounds on the robot. Only one source runs at a time, and
/// only while the robot's status is fresh (SAFE-9).
class AudioController {
  AudioController({
    required this.createSink,
    required this.microphone,
    required MonotonicClock clock,
    required Scheduler scheduler,
    required this.endpoint,
    required this.isStatusFresh,
    required this.talkLevel,
    required this.clipLevel,
    required this.onChange,
    required this.onProblem,
  }) {
    _player = ClipPlayer(
      clock: clock,
      scheduler: scheduler,
      send: (packet) => _send(packet, clipLevel()),
      onEnd: _finish,
    );
    _voice = PacketPacer(
      clock: clock,
      scheduler: scheduler,
      send: (packet) => _send(packet, talkLevel()),
    );
  }

  /// A single lost packet is not worth ending the sound.
  static const _allowedSendErrors = 3;

  final DatagramSinkFactory createSink;
  final MicLine microphone;
  final RobotEndpoint? Function() endpoint;
  final bool Function() isStatusFresh;

  /// Asked for every packet, so a change works at once (F-15).
  final int Function() talkLevel;
  final int Function() clipLevel;
  final void Function() onChange;
  final void Function(AudioProblem problem) onProblem;

  late final ClipPlayer _player;
  late final PacketPacer _voice;
  DatagramSink? _sink;
  MicRun? _talk;
  int _run = 0;
  int _sendErrors = 0;
  AudioActivity _activity = AudioActivity.idle;

  AudioActivity get activity => _activity;

  /// What is being played, as passed to [play].
  Object? playing;

  /// Loudness of the own voice from 0 to 1.
  double level = 0;

  /// Raw reason of the last problem, only for Diagnostics.
  String lastError = '';

  Duration get remaining => _player.remaining;

  /// Talking interrupts any sound.
  Future<void> startTalking() async {
    if (_activity == AudioActivity.talking || !isStatusFresh()) return;
    if (!await _begin(AudioActivity.talking)) return;
    final packets = PacketBuilder();
    _talk = microphone.start(
      onSamples: (samples) {
        if (!isStatusFresh()) return stop();
        level = loudness(samples);
        packets.add(encodePcm16(samples)).forEach(_voice.add);
        onChange();
      },
      onEnd: (failure, {required started}) {
        if (failure == null) return;
        lastError = microphone.lastError;
        stop();
        onProblem(switch (failure) {
          MicFailure.denied => AudioProblem.micDenied,
          MicFailure.busy when started => AudioProblem.micLost,
          MicFailure.busy => AudioProblem.micBusy,
        });
      },
    );
  }

  void stopTalking() {
    if (_activity == AudioActivity.talking) stop();
  }

  /// A new sound replaces the running one.
  Future<void> play(Object id, Uint8List pcm) async {
    if (!isStatusFresh() || !await _begin(AudioActivity.playing, id)) return;
    _player.play(pcm);
    onChange();
  }

  /// Ends whatever runs, at once.
  void stop() {
    _run++;
    final wasActive = _activity != AudioActivity.idle;
    _activity = AudioActivity.idle;
    playing = null;
    level = 0;
    _player.stop();
    _voice.stop();
    _talk?.end();
    _talk = null;
    _sink?.close();
    _sink = null;
    if (wasActive) onChange();
  }

  void _finish() => stop();

  /// False when something else started or stopped it meanwhile.
  Future<bool> _begin(AudioActivity activity, [Object? id]) async {
    stop();
    final run = _run;
    final target = endpoint();
    if (target == null) return false;
    _activity = activity;
    playing = id;
    _sendErrors = 0;
    onChange();
    final sink = createSink();
    try {
      await sink.open(
        host: target.host,
        port: target.audioPort,
        localPort: target.localAudioPort,
      );
    } on DatagramException catch (error) {
      sink.close();
      if (run == _run) _sendFailed(error);
      return false;
    }
    if (run != _run) {
      sink.close();
      return false;
    }
    _sink = sink;
    return true;
  }

  void _send(Uint8List packet, int percent) {
    if (!isStatusFresh()) return stop();
    try {
      _sink?.send(scalePcm16(packet, percent));
      _sendErrors = 0;
    } on DatagramException catch (error) {
      if (++_sendErrors >= _allowedSendErrors) _sendFailed(error);
    }
  }

  void _sendFailed(DatagramException error) {
    lastError = '$error';
    stop();
    onProblem(AudioProblem.sendFailed);
  }
}
