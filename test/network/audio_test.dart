import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/audio/audio_controller.dart';
import 'package:yapwheel/core/audio/mic_line.dart';
import 'package:yapwheel/core/control/link_state.dart';
import 'package:yapwheel/core/sim/robot_model.dart';
import 'package:yapwheel/core/sim/robot_simulator.dart';
import 'package:yapwheel/platform/io/system_time.dart';
import 'package:yapwheel/platform/io/udp_datagram_sink.dart';

import '../support/fake_mic.dart';

void main() {
  test('talking over real UDP: 1280 bytes in the right rhythm', () async {
    const scheduler = SystemScheduler();
    final robot = RobotSimulator(RobotModel(SystemClock()), scheduler);
    await robot.start();
    addTearDown(robot.close);
    final problems = <AudioProblem>[];
    final audio = AudioController(
      createSink: UdpDatagramSink.new,
      microphone: MicLine(FakeMic(scheduler)),
      clock: SystemClock(),
      scheduler: scheduler,
      endpoint: () => RobotEndpoint(
        host: '127.0.0.1',
        audioPort: robot.audioPort,
        localAudioPort: 0,
      ),
      isStatusFresh: () => true,
      talkLevel: () => 40,
      clipLevel: () => 40,
      onChange: () {},
      onProblem: problems.add,
    );
    await audio.startTalking();
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    audio.stop();
    await Future<void>.delayed(const Duration(milliseconds: 50));

    final packets = robot.model.audioPackets;
    // 1.5 s carry 25.8 packets. A busy computer may deliver a few less.
    expect(packets.length, inInclusiveRange(18, 27));
    expect(packets.every((packet) => packet.length == 1280), isTrue);
    final times = robot.model.audioTimes;
    final average =
        (times.last - times.first).inMicroseconds / 1000 / (times.length - 1);
    expect(average, closeTo(58.05, 12));
    expect(problems, isEmpty);
    expect(robot.model.errors, isEmpty);
  });

  test('the real robot gets port 8081 on both sides', () {
    const robot = RobotEndpoint(host: 'robot');
    expect((robot.audioPort, robot.localAudioPort), (8081, 8081));
  });
}
