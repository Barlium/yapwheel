import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/control/control_engine.dart';
import 'package:yapwheel/core/control/link_event.dart';
import 'package:yapwheel/core/input/drive_command.dart';
import 'package:yapwheel/core/ports/control_transport.dart';

import '../../support/fake_time.dart';
import '../../support/fake_transport.dart';

/// The engine alone. The test delivers every status itself.
class _Bench {
  _Bench(this.time) {
    network = FakeNetwork(time, time.scheduler);
    engine = ControlEngine(
      createTransport: network.createTransport,
      clock: time,
      scheduler: time.scheduler,
      emit: events.add,
    );
  }

  final FakeTime time;
  final events = <LinkEvent>[];
  late final FakeNetwork network;
  late final ControlEngine engine;

  FakeControlTransport get transport => network.transport;
  List<SentPacket> get sent => transport.sent;
  Iterable<Type> get eventTypes =>
      events.where((event) => event is! LinkSent).map((e) => e.runtimeType);

  void connect({bool status = true}) {
    engine.connect(1, 'robot', 2000, const Duration(seconds: 3));
    time.settle();
    if (status) this.status();
  }

  void status() {
    transport.deliverStatus();
    time.settle();
  }

  void drive(int throttle, {int steering = 0, int gesture = 1}) =>
      engine.heartbeat(
        DriveCommand(throttle: throttle, steering: steering, gesture: gesture),
      );

  /// Lets [ms] pass with a living user interface and robot.
  void live(int ms, {int throttle = 0, int gesture = 1}) {
    for (var passed = 0; passed < ms; passed += 40) {
      time.advance(40);
      drive(throttle, gesture: gesture);
      if (passed % 200 == 0) status();
    }
  }
}

void _bench(String name, void Function(_Bench bench) body) =>
    test(name, () => inFakeTime((time) => body(_Bench(time))));

void main() {
  _bench('SAFE-1 driving stays locked until the first status', (bench) {
    bench.connect(status: false);
    expect(bench.transport.target, ('robot', 2000));
    expect(bench.transport.timeout, const Duration(seconds: 3));
    bench.drive(6);
    bench.time.advance(500);
    bench.drive(6);
    expect(bench.sent.map((packet) => packet.axes).toSet(), {(0, 0)});
    expect(bench.eventTypes, [LinkOpened]);
    bench.status();
    expect(bench.eventTypes, [LinkOpened, LinkStatus, LinkUnlocked]);
    bench.drive(6, gesture: 2);
    expect(bench.sent.last.axes, (6, 0));
  });

  _bench('SAFE-2 status 1999 ms old: driving, 2001 ms: neutral', (bench) {
    bench.connect();
    final start = bench.time.ms;
    bench.drive(6);
    while (bench.time.ms - start < 1999) {
      final step = 1999 - (bench.time.ms - start);
      bench.time.advance(step < 40 ? step : 40);
      bench.drive(6);
    }
    expect(bench.sent.last.axes, (6, 0));
    expect(bench.eventTypes, isNot(contains(LinkLocked)));
    bench.time.advance(2);
    expect(bench.sent.last.axes, (0, 0));
    expect(bench.sent.last.ms - start, inInclusiveRange(1999, 2001));
    final locked = bench.events.whereType<LinkLocked>().single;
    expect(locked.reason, LockReason.statusMissing);
  });

  _bench('SAFE-3 heartbeat 749 ms old: driving, 751 ms: neutral', (bench) {
    bench.connect();
    bench.drive(6);
    final start = bench.time.ms;
    bench.time.advance(400);
    bench.status();
    bench.time.advance(349);
    expect(bench.sent.last.axes, (6, 0));
    expect(bench.eventTypes, isNot(contains(LinkLocked)));
    bench.time.advance(2);
    expect(bench.sent.last.axes, (0, 0));
    expect(bench.sent.last.ms - start, inInclusiveRange(749, 751));
    final locked = bench.events.whereType<LinkLocked>().single;
    expect(locked.reason, LockReason.heartbeatMissing);
  });

  _bench('SAFE-4 after a lock only a new gesture drives', (bench) {
    bench.connect();
    bench.drive(6);
    bench.time.advance(800);
    expect(bench.sent.last.axes, (0, 0));
    bench.live(1000, throttle: 6);
    expect(bench.sent.last.axes, (0, 0), reason: 'the finger is still down');
    bench.drive(6, gesture: 2);
    bench.time.advance(40);
    expect(bench.sent.last.axes, (6, 0));
  });

  _bench('SAFE-4 a gesture that began during the lock stays blocked', (bench) {
    bench.connect();
    bench.drive(6);
    bench.time.advance(1990);
    bench.drive(6, gesture: 2);
    bench.time.advance(100);
    bench.drive(6, gesture: 3);
    bench.status();
    bench.live(200, throttle: 6, gesture: 3);
    expect(bench.sent.last.axes, (0, 0));
    bench.live(80, throttle: 6, gesture: 4);
    expect(bench.sent.last.axes, (6, 0));
  });

  _bench('a late heartbeat is noticed even before the timer runs', (bench) {
    bench.connect();
    bench.drive(6);
    bench.time.advance(700);
    bench.status();
    bench.time.advance(49);
    bench.drive(6);
    expect(bench.sent.last.axes, (6, 0));
  });

  _bench('SAFE-7 stop is immediate and blocks the running gesture', (bench) {
    bench.connect();
    bench.drive(6);
    bench.time.advance(5);
    final now = bench.time.ms;
    bench.engine.stop();
    expect((bench.sent.last.axes, bench.sent.last.ms), ((0, 0), now));
    bench.live(200, throttle: 6);
    expect(bench.sent.last.axes, (0, 0));
    bench.live(80, throttle: 6, gesture: 2);
    expect(bench.sent.last.axes, (6, 0));
  });

  _bench('SAFE-7 stop sends even while locked', (bench) {
    bench.connect(status: false);
    final count = bench.sent.length;
    bench.engine.stop();
    expect(bench.sent, hasLength(count + 1));
  });

  _bench('SAFE-8 the last packet before closing is neutral', (bench) {
    bench.connect();
    bench.drive(6);
    bench.engine.disconnect();
    bench.time.settle();
    expect(bench.sent.last.axes, (0, 0));
    expect(bench.transport.closed, isTrue);
    expect((bench.events.last as LinkClosed).error, isNull);
  });

  _bench('SAFE-10 impossible axes throw and are never sent', (bench) {
    bench.connect();
    for (final value in [-32, 32]) {
      expect(() => bench.drive(value), throwsArgumentError);
      expect(() => bench.drive(0, steering: value), throwsArgumentError);
    }
    expect(bench.sent.map((packet) => packet.axes).toSet(), {(0, 0)});
  });

  _bench('10 s standing still: a packet at least every 150 ms', (bench) {
    bench.connect();
    bench.live(10000);
    final times = [for (final packet in bench.sent) packet.ms];
    expect(bench.time.ms - times.last, lessThanOrEqualTo(150));
    for (var i = 1; i < times.length; i++) {
      expect(times[i] - times[i - 1], lessThanOrEqualTo(150));
    }
  });

  _bench('100 changes in 1 s: at most 26 packets, newest value wins', (bench) {
    bench.connect();
    bench.time.advance(200);
    final before = bench.sent.length;
    for (var i = 0; i < 100; i++) {
      bench.drive(1 + i % 31, steering: i % 7);
      bench.time.advance(10);
    }
    expect(bench.sent.length - before, lessThanOrEqualTo(26));
    bench.time.advance(40);
    expect(bench.sent.last.axes, (1 + 99 % 31, 99 % 7));
  });

  _bench('neutral goes out at once, 5 ms after the last packet', (bench) {
    bench.connect();
    bench.time.advance(100);
    bench.drive(6);
    bench.time.advance(5);
    bench.drive(0);
    expect(bench.sent.last.axes, (0, 0));
    expect(bench.sent.last.ms, bench.time.ms);
    expect(bench.sent[bench.sent.length - 2].ms, bench.time.ms - 5);
  });

  _bench('a write error ends the connection without a crash', (bench) {
    bench.connect();
    bench.network.failWrites = true;
    bench.drive(6);
    bench.time.advance(40);
    final closed = bench.events.last as LinkClosed;
    expect(closed.error!.kind, LinkFailureKind.closed);
    expect(bench.transport.closed, isTrue);
    bench.drive(6);
    bench.engine.stop();
    bench.time.advance(5000);
    expect(bench.events.last, same(closed));
  });

  _bench('a write error while disconnecting still closes', (bench) {
    bench.connect();
    bench.network.failWrites = true;
    bench.engine.disconnect();
    bench.time.settle();
    expect(bench.transport.closed, isTrue);
    expect((bench.events.last as LinkClosed).error, isNull);
  });

  _bench('a write error during the lock reports the end only', (bench) {
    bench.connect();
    bench.drive(6);
    bench.network.failWrites = true;
    bench.time.advance(5000);
    expect(bench.eventTypes.last, LinkClosed);
    expect(bench.eventTypes, isNot(contains(LinkLocked)));
  });

  _bench('the robot hanging up is an error, not a silent end', (bench) {
    bench.connect();
    bench.transport.drop();
    bench.time.settle();
    final closed = bench.events.last as LinkClosed;
    expect(closed.error!.kind, LinkFailureKind.closed);
  });

  _bench('a failed connection is reported with its reason', (bench) {
    bench.network.connectFailure = LinkFailureKind.refused;
    bench.connect(status: false);
    final closed = bench.events.single as LinkClosed;
    expect(closed.error!.kind, LinkFailureKind.refused);
    expect('${closed.error}', contains('refused'));
  });

  _bench('disconnecting while connecting closes the late socket', (bench) {
    bench.network.connectDelay = const Duration(seconds: 1);
    bench.connect(status: false);
    bench.engine.connect(2, 'other', 1, Duration.zero);
    expect(bench.network.transports, hasLength(1));
    bench.engine.disconnect();
    bench.time.advance(1500);
    expect(bench.sent.single.axes, (0, 0));
    expect(bench.transport.closed, isTrue);
    expect(bench.eventTypes, [LinkClosed]);
  });
}
