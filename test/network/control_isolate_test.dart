import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/control/control_isolate.dart';
import 'package:yapwheel/core/control/control_session.dart';
import 'package:yapwheel/core/control/link_event.dart';
import 'package:yapwheel/core/control/link_state.dart';
import 'package:yapwheel/core/input/drive_input.dart';
import 'package:yapwheel/core/ports/control_transport.dart';
import 'package:yapwheel/core/sim/robot_model.dart';
import 'package:yapwheel/core/sim/robot_simulator.dart';
import 'package:yapwheel/platform/io/system_time.dart';
import 'package:yapwheel/platform/io/tcp_control_transport.dart';

import '../support/fake_platform.dart';

SystemScheduler _scheduler() => const SystemScheduler();

const environment = IsolateEnvironment(
  createTransport: TcpControlTransport.create,
  createClock: SystemClock.new,
  createScheduler: _scheduler,
);

/// Real sockets and isolates on 127.0.0.1.
void main() {
  late RobotModel model;
  late RobotSimulator robot;
  late DriveInput input;
  late ControlIsolate link;
  late ControlSession session;
  final clock = SystemClock();

  setUp(() async {
    model = RobotModel(clock);
    robot = RobotSimulator(model, const SystemScheduler());
    await robot.start();
    link = ControlIsolate(environment);
    input = DriveInput(onChange: () => session.push());
    session = ControlSession(
      link: link,
      binder: FakeNetworkBinder(),
      clock: clock,
      scheduler: const SystemScheduler(),
      command: () => input.command,
      onTelemetry: () {},
      onState: (state) => input.enabled = state.phase == LinkPhase.ready,
    );
  });
  tearDown(() async {
    await session.dispose();
    await robot.close();
    expect(model.errors, isEmpty);
  });

  Future<Duration> until(bool Function() condition) async {
    final start = clock.elapsed;
    while (!condition()) {
      if (clock.elapsed - start > const Duration(seconds: 6)) fail('timeout');
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
    return clock.elapsed - start;
  }

  Future<void> connect() async {
    unawaited(
      session.connect(
        RobotEndpoint(host: '127.0.0.1', controlPort: robot.controlPort),
      ),
    );
    await until(() => session.state.phase == LinkPhase.ready);
  }

  bool driving() => model.lastCommand?.throttle == 6;
  bool standing() => model.lastCommand?.isNeutral ?? false;

  test(
    'connect, drive, stop, disconnect: the last packet is neutral',
    () async {
      await connect();
      input.stickDown(1, 0, -1);
      final reaction = await until(driving);
      expect(reaction.inMilliseconds, lessThan(200));
      input.cancelAll();
      session.stop();
      await until(standing);
      input.stickDown(2, 0, -1);
      await until(driving);
      await session.disconnect();
      await until(standing);
      final count = model.commands.length;
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(model.commands, hasLength(count));
    },
  );

  test('from the joystick to the packet in less than 50 ms', () async {
    await connect();
    final times = <int>[];
    input.stickDown(1, 0, -.5);
    for (var i = 0; i < 40; i++) {
      final target = i.isEven ? 6 : 3;
      input.stickMove(1, 0, i.isEven ? -1 : -.5);
      final time = await until(() => model.lastCommand?.throttle == target);
      times.add(time.inMilliseconds);
      // Not in step with the 40 ms between two packets.
      await Future<void>.delayed(Duration(milliseconds: 11 + 7 * (i % 5)));
    }
    times.sort();
    // Half of the time counts, because other tests run at the same moment.
    expect(times[times.length ~/ 2], lessThan(50), reason: '$times');
    printOnFailure('$times');
  });

  test(
    'SAFE-2 silence: neutral within 2.3 s, SAFE-4 until pressed again',
    () async {
      await connect();
      input.stickDown(1, 0, -1);
      await until(driving);
      model.statusPaused = true;
      final reaction = await until(standing);
      expect(reaction.inMilliseconds, lessThan(2300));
      await until(() => session.state.phase == LinkPhase.locked);
      model.statusPaused = false;
      await until(() => session.state.phase == LinkPhase.ready);
      input.stickMove(1, 0, -1);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(standing(), isTrue);
      input.stickDown(2, 0, -1);
      await until(driving);
    },
  );

  test('SAFE-3 a blocked main isolate stops the robot', () async {
    // The robot has to live outside the isolate that gets blocked.
    final process = await Process.start('dart', [
      'run',
      'tool/fake_robot.dart',
      '--free-ports',
    ]);
    addTearDown(process.kill);
    final output = StreamIterator(
      process.stdout.transform(const SystemEncoding().decoder),
    );
    await output.moveNext();
    final port = RegExp(r'control=(\d+)').firstMatch(output.current)![1]!;
    final locks = <LockReason>[];
    final sent = <(int, bool)>[];
    link.events.listen((event) {
      if (event is LinkLocked) locks.add(event.reason);
      if (event is LinkSent) sent.add((event.bytes[9], event.bytes[7] == 0));
    });
    unawaited(
      session.connect(
        RobotEndpoint(host: '127.0.0.1', controlPort: int.parse(port)),
      ),
    );
    await until(() => session.state.phase == LinkPhase.ready);
    input.stickDown(1, 0, -1);
    await until(() => sent.isNotEmpty && sent.last.$1 == 6);
    final watch = Stopwatch()..start();
    while (watch.elapsedMilliseconds < 1000) {}
    await until(() => locks.isNotEmpty);
    expect(locks, [LockReason.heartbeatMissing]);
    expect(sent.last, (0, true));
    await until(() => session.state.phase == LinkPhase.ready);
    input.stickMove(1, 0, -1);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(sent.last.$1, 0, reason: 'SAFE-4');
  });

  test('a refused connection arrives as an event', () async {
    final port = robot.controlPort;
    await robot.close();
    unawaited(
      session.connect(RobotEndpoint(host: '127.0.0.1', controlPort: port)),
    );
    await until(() => session.state.phase == LinkPhase.failed);
    expect(session.state.failure, LinkFailureKind.refused);
  });

  test('an isolate that was never used can be disposed', () async {
    await ControlIsolate(environment).dispose();
  });
}
