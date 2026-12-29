import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/audio/audio_controller.dart';
import 'package:yapwheel/core/audio/mic_line.dart';
import 'package:yapwheel/core/audio/pcm.dart';
import 'package:yapwheel/core/audio/sound_recorder.dart';
import 'package:yapwheel/core/control/link_state.dart';
import 'package:yapwheel/core/ports/mic_source.dart';
import 'package:yapwheel/core/sim/robot_model.dart';

import '../../support/fake_mic.dart';
import '../../support/fake_time.dart';
import '../../support/fake_transport.dart';

class Rig {
  Rig(this.time) {
    robot = RobotModel(time);
    network = FakeNetwork(time, time.scheduler, model: robot);
    mic = FakeMic(time.scheduler);
    line = MicLine(mic);
    audio = AudioController(
      createSink: network.createDatagrams,
      microphone: line,
      clock: time,
      scheduler: time.scheduler,
      endpoint: () => const RobotEndpoint(host: 'robot'),
      isStatusFresh: () => isFresh,
      talkLevel: () => talkLevel,
      clipLevel: () => 100,
      onChange: () => changes++,
      onProblem: problems.add,
    );
  }

  final FakeTime time;
  late final RobotModel robot;
  late final FakeNetwork network;
  late final FakeMic mic;
  late final MicLine line;
  late final AudioController audio;
  final problems = <AudioProblem>[];
  bool isFresh = true;
  int talkLevel = 100;
  int changes = 0;

  int get packets => robot.audioPackets.length;

  double peak(Uint8List packet) =>
      decodePcm16(packet).reduce((a, b) => a.abs() > b.abs() ? a : b).abs();
}

void main() {
  void audioTest(String name, void Function(Rig rig, FakeTime time) body) =>
      test(
        name,
        () => inFakeTime((time) {
          final rig = Rig(time);
          body(rig, time);
          rig.audio.stop();
          time.advance(1000);
          expect(rig.robot.errors, isEmpty);
          expect(rig.mic.isOpen, isFalse);
          expect(rig.network.datagrams.every((sink) => sink.closed), isTrue);
        }),
      );

  group('talking', () {
    audioTest('F-14 a burst from the microphone never sends too fast', (
      rig,
      time,
    ) {
      rig.mic.burst = const Duration(milliseconds: 800);
      rig.audio.startTalking();
      time.advance(3000);
      final times = [
        for (final time in rig.robot.audioTimes) time.inMilliseconds,
      ];
      for (var i = 2; i < times.length; i++) {
        expect(times[i] - times[i - 2], greaterThan(56), reason: '$times');
      }
      // Old words are dropped instead of being heard late.
      expect(rig.packets, inInclusiveRange(48, 54));
    });

    for (final rate in [44100, 48000, 16000]) {
      audioTest('F-14 $rate Hz arrives at the right speed', (rig, time) {
        rig.mic.rate = rate;
        rig.audio.startTalking();
        time.advance(5900);
        // 5.8 s carry 100 packets.
        expect(rig.packets, inInclusiveRange(99, 102));
        expect(rig.peak(rig.robot.audioPackets.last), closeTo(20000, 300));
      });
    }

    audioTest('uses port 8081 on both sides', (rig, time) {
      rig.audio.startTalking();
      time.advance(1000);
      expect(rig.network.datagrams.single.target, (
        host: 'robot',
        port: 8081,
        localPort: 8081,
      ));
    });

    audioTest('F-15 the volume changes while talking', (rig, time) {
      rig.audio.startTalking();
      time.advance(1000);
      rig.talkLevel = 10;
      final before = rig.packets;
      time.advance(200);
      expect(rig.packets, greaterThan(before));
      expect(rig.peak(rig.robot.audioPackets.last), closeTo(2000, 50));
    });

    audioTest('F-14 release and press again quickly', (rig, time) {
      rig.mic.delay = const Duration(milliseconds: 80);
      for (var i = 0; i < 5; i++) {
        rig.audio.startTalking();
        time.advance(30);
        rig.audio.stopTalking();
        time.advance(5);
      }
      rig.audio.startTalking();
      time.advance(1000);
      expect(rig.audio.activity, AudioActivity.talking);
      expect(rig.mic.isOpen, isTrue);
      expect(rig.packets, greaterThan(8));
      rig.audio.stopTalking();
      expect(rig.audio.activity, AudioActivity.idle);
      final count = rig.packets;
      time.advance(1000);
      expect(rig.packets, count);
      expect(
        rig.mic.log.where((entry) => entry == 'start').length,
        rig.mic.log.where((entry) => entry == 'stop').length,
      );
    });

    audioTest('SAFE-9 an old status ends it', (rig, time) {
      rig.audio.startTalking();
      time.advance(1000);
      rig.isFresh = false;
      final count = rig.packets;
      time.advance(1000);
      expect(rig.audio.activity, AudioActivity.idle);
      expect(rig.packets, count);
      rig.audio.startTalking();
      time.advance(1000);
      expect(rig.audio.activity, AudioActivity.idle);
    });

    audioTest('shows the level only while talking', (rig, time) {
      rig.audio.startTalking();
      time.advance(1000);
      expect(rig.audio.level, greaterThan(.5));
      rig.audio.stopTalking();
      expect(rig.audio.level, 0);
    });

    for (final (failure, problem) in [
      (MicFailure.denied, AudioProblem.micDenied),
      (MicFailure.busy, AudioProblem.micBusy),
    ]) {
      audioTest('microphone ${failure.name} is reported once', (rig, time) {
        rig.mic.failure = failure;
        rig.audio.startTalking();
        time.advance(1000);
        expect(rig.problems, [problem]);
        expect(rig.audio.activity, AudioActivity.idle);
        expect(rig.audio.lastError, contains('fake'));
        rig.mic.failure = null;
        rig.audio.startTalking();
        time.advance(1000);
        expect(rig.packets, greaterThan(5));
      });
    }

    audioTest('losing the microphone is reported', (rig, time) {
      rig.audio.startTalking();
      time.advance(1000);
      rig.mic.interrupt();
      time.advance(1000);
      expect(rig.problems, [AudioProblem.micLost]);
      rig.audio.startTalking();
      time.advance(1000);
      rig.mic.breakDown();
      time.advance(1000);
      expect(rig.problems, [AudioProblem.micLost, AudioProblem.micLost]);
    });

    audioTest('a headset may change the rate', (rig, time) {
      rig.audio.startTalking();
      time.advance(1000);
      rig.mic
        ..rate = 16000
        ..stream!.sampleRate = 16000;
      final before = rig.packets;
      time.advance(2000);
      expect(rig.packets - before, closeTo(34, 2));
    });
  });

  group('sounds', () {
    final twoSeconds = encodePcm16(List.filled(22050, 5000));

    audioTest('100 packets take 5.8 s, never more than 2 ahead', (rig, time) {
      rig.audio.play('a', encodePcm16(List.filled(64000, 5000)));
      time.settle();
      for (var ms = 0; ms < 5790; ms += 10) {
        final played = ms / (640 / 11.025);
        expect(rig.packets - played, inInclusiveRange(0, 2.01));
        time.advance(10);
      }
      expect(rig.packets, 100);
      time.advance(30);
      expect(rig.audio.activity, AudioActivity.idle);
    });

    audioTest('counts down and ends', (rig, time) {
      rig.audio.play('hello', twoSeconds);
      time.advance(1000);
      expect(rig.audio.playing, 'hello');
      expect(rig.audio.remaining.inMilliseconds, closeTo(1030, 40));
      time.advance(1100);
      expect(rig.audio.playing, isNull);
      expect(rig.audio.remaining, Duration.zero);
      expect(rig.packets, 35);
    });

    audioTest('a new sound replaces the running one', (rig, time) {
      rig.audio.play('a', twoSeconds);
      time.advance(1000);
      rig.audio.play('b', twoSeconds);
      time.advance(500);
      expect(rig.audio.playing, 'b');
      expect(rig.network.datagrams.first.closed, isTrue);
      expect(rig.network.datagrams.where((sink) => !sink.closed), hasLength(1));
    });

    audioTest('talking interrupts a sound', (rig, time) {
      rig.audio.play('a', twoSeconds);
      time.advance(500);
      rig.audio.startTalking();
      time.advance(500);
      expect(rig.audio.activity, AudioActivity.talking);
      expect(rig.audio.playing, isNull);
      expect(rig.peak(rig.robot.audioPackets.last), closeTo(20000, 300));
    });

    audioTest('releasing talk does not end a sound', (rig, time) {
      rig.audio.play('a', twoSeconds);
      time.advance(100);
      rig.audio.stopTalking();
      expect(rig.audio.activity, AudioActivity.playing);
    });

    audioTest('SAFE-9 an old status ends it', (rig, time) {
      rig.audio.play('a', twoSeconds);
      time.advance(500);
      rig.isFresh = false;
      final count = rig.packets;
      time.advance(1000);
      expect((rig.packets, rig.audio.playing), (count, null));
      rig.audio.play('a', twoSeconds);
      time.advance(1000);
      expect(rig.packets, count);
    });

    audioTest('after a hang it goes on without a burst', (rig, time) {
      rig.audio.play('a', twoSeconds);
      time.advance(300);
      final before = rig.packets;
      time.hang(900);
      expect(rig.packets - before, lessThanOrEqualTo(2));
      time.advance(2500);
      expect(rig.packets, 35);
    });
  });

  group('network', () {
    audioTest('a taken port is reported', (rig, time) {
      rig.network.failDatagramOpen = true;
      rig.audio.startTalking();
      time.advance(1000);
      expect(rig.problems, [AudioProblem.sendFailed]);
      expect(rig.mic.log, isEmpty);
    });

    audioTest('single send errors are fine, many end it', (rig, time) {
      rig.audio.startTalking();
      time.advance(1000);
      rig.network.failDatagrams = true;
      time.advance(60);
      rig.network.failDatagrams = false;
      time.advance(200);
      expect(rig.audio.activity, AudioActivity.talking);
      rig.network.failDatagrams = true;
      time.advance(1000);
      expect(rig.problems, [AudioProblem.sendFailed]);
      expect(rig.audio.activity, AudioActivity.idle);
    });
  });

  group('N-05 recording', () {
    void recorderTest(
      String name,
      void Function(
        Rig rig,
        SoundRecorder recorder,
        List<(Uint8List?, MicFailure?)> results,
        FakeTime time,
      )
      body,
    ) => audioTest(name, (rig, time) {
      final results = <(Uint8List?, MicFailure?)>[];
      final recorder = SoundRecorder(
        microphone: rig.line,
        onChange: () {},
        onEnd: (pcm, failure) => results.add((pcm, failure)),
      );
      body(rig, recorder, results, time);
    });

    recorderTest('keeps what was said', (rig, recorder, results, time) {
      recorder
        ..start()
        ..start();
      time.advance(2000);
      expect(recorder.length.inMilliseconds, closeTo(2000, 30));
      recorder.stop();
      expect(recorder.isRecording, isFalse);
      expect(results.single.$1!.length, closeTo(44100, 700));
    });

    recorderTest('ends after 30 s', (rig, recorder, results, time) {
      recorder.start();
      time.advance(31000);
      expect(recorder.isRecording, isFalse);
      expect(results.single.$1!.length, 30 * 11025 * 2);
    });

    recorderTest('too short, cancelled, denied, lost', (
      rig,
      recorder,
      results,
      time,
    ) {
      recorder.start();
      time.advance(100);
      recorder.stop();
      expect(results.last, (null, null));
      time.advance(1000);

      recorder.start();
      time.advance(1000);
      recorder.cancel();
      expect(results.last, (null, null));
      time.advance(1000);

      rig.mic.failure = MicFailure.denied;
      recorder.start();
      time.advance(1000);
      expect(results.last, (null, MicFailure.denied));

      rig.mic.failure = null;
      recorder.start();
      time.advance(1000);
      rig.mic.interrupt();
      time.settle();
      expect(results.last.$1, isNotNull, reason: 'the part before counts');
      expect(results, hasLength(4));
    });
  });
}
