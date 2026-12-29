import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/control/link_state.dart';
import 'package:yapwheel/core/ports/control_transport.dart';
import 'package:yapwheel/core/ports/network_binder.dart';

import '../support/drive_rig.dart';
import '../support/fake_time.dart';

void _rig(
  String name,
  void Function(DriveRig rig, FakeTime time) body, {
  Duration retryWindow = Duration.zero,
}) => test(
  name,
  () => inFakeTime((time) {
    final rig = DriveRig(time, retryWindow: retryWindow);
    body(rig, time);
    expect(rig.robot.errors, isEmpty);
  }),
);

void main() {
  for (final kind in ControlKind.values) {
    group(kind.name, () {
      _rig('SAFE-1 pressed before the first status: no driving', (rig, time) {
        rig.robot.statusPaused = true;
        rig.connect();
        rig.press(kind);
        time.advance(500);
        rig.robot.statusPaused = false;
        time.advance(300);
        rig.keepPushing(kind);
        time.advance(300);
        expect(rig.phase, LinkPhase.ready);
        expect(rig.robot.commands.every((c) => c.isNeutral), isTrue);
      });

      _rig('drives, and SAFE-5 releasing stops at once', (rig, time) {
        rig.connect();
        rig.press(kind);
        time.advance(100);
        expect(rig.axes, (6, 0));
        rig.input.release(1);
        expect(rig.axes, (0, 0));
        expect(rig.robot.lastCommand!.time, time.elapsed);
      });

      _rig('SAFE-2 and SAFE-4 silence locks until a new press', (rig, time) {
        rig.connect();
        rig.press(kind);
        time.advance(100);
        rig.robot.statusPaused = true;
        time.advance(2100);
        expect(rig.phase, LinkPhase.locked);
        expect(rig.axes, (0, 0));
        rig.robot.statusPaused = false;
        rig.keepPushing(kind);
        time.advance(500);
        rig.keepPushing(kind);
        time.advance(100);
        expect(rig.phase, LinkPhase.ready);
        expect(rig.axes, (0, 0));
        rig.input.release(1);
        rig.press(kind);
        time.advance(100);
        expect(rig.axes, (6, 0));
      });

      _rig('SAFE-7 stop with the finger down stays stopped', (rig, time) {
        rig.connect();
        rig.press(kind);
        time.advance(100);
        rig.input.cancelAll();
        rig.session.stop();
        expect(rig.axes, (0, 0));
        rig.keepPushing(kind);
        time.advance(500);
        expect(rig.axes, (0, 0));
      });

      _rig('SAFE-8 disconnecting ends with a neutral packet', (rig, time) {
        rig.connect();
        rig.press(kind);
        time.advance(100);
        rig.session.disconnect();
        time.settle();
        expect(rig.axes, (0, 0));
        expect(rig.network.transport.closed, isTrue);
        expect(rig.phase, LinkPhase.disconnected);
      });
    });
  }

  _rig('F-03 disconnected, connecting, waiting, ready', (rig, time) {
    rig.robot.statusPaused = true;
    rig.connect();
    expect(rig.states.map((s) => s.phase), [
      LinkPhase.connecting,
      LinkPhase.waitingForStatus,
    ]);
    expect(rig.session.state.showsCockpit, isFalse);
    expect(rig.session.isStatusFresh, isFalse);
    rig.robot.statusPaused = false;
    time.advance(250);
    expect(rig.phase, LinkPhase.ready);
    expect(rig.session.state.showsCockpit, isTrue);
    expect(rig.session.isStatusFresh, isTrue);
    expect(rig.session.battery, 60);
    expect(rig.session.wifi, 5);
    expect(rig.session.statusAge!.inMilliseconds, lessThan(200));
    expect(rig.session.lastSent, hasLength(22));
    expect(rig.telemetryCount, greaterThan(0));
    rig.robot.wifi = 7;
    time.advance(250);
    expect(rig.session.wifi, isNull);
  });

  _rig('no status for 5 s explains itself and keeps waiting', (rig, time) {
    rig.robot.statusPaused = true;
    rig.connect();
    time.advance(4999);
    expect(rig.session.state.isSlow, isFalse);
    time.advance(2);
    expect(rig.session.state.isSlow, isTrue);
    time.advance(30000);
    expect(rig.phase, LinkPhase.waitingForStatus);
    rig.robot.statusPaused = false;
    time.advance(250);
    expect(rig.phase, LinkPhase.ready);
  });

  for (final kind in [
    LinkFailureKind.refused,
    LinkFailureKind.timeout,
    LinkFailureKind.unreachable,
    LinkFailureKind.permission,
  ]) {
    _rig('N-04 failure ${kind.name} is passed on', (rig, time) {
      rig.network.connectFailure = kind;
      rig.connect();
      expect(rig.phase, LinkPhase.failed);
      expect(rig.session.state.failure, kind);
      expect(rig.session.state.wasConnected, isFalse);
      expect(rig.session.lastError, 'fake');
      expect(rig.binder.released, 1);
    });
  }

  _rig('connecting twice opens one connection', (rig, time) {
    rig.connect();
    rig.connect();
    expect(rig.network.transports, hasLength(1));
    expect(rig.binder.timeouts, [const Duration(seconds: 5)]);
  });

  _rig('cancelling while connecting stays disconnected', (rig, time) {
    rig.network.connectDelay = const Duration(seconds: 1);
    rig.connect();
    rig.session.disconnect();
    time.advance(5000);
    expect(rig.phase, LinkPhase.disconnected);
    expect(rig.network.transport.closed, isTrue);
  });

  _rig('cancelling while binding opens nothing', (rig, time) {
    rig.binder.pending = Completer();
    rig.connect();
    rig.session.disconnect();
    rig.binder.pending!.complete(BindResult.bound);
    time.advance(100);
    expect(rig.network.transports, isEmpty);
  });

  _rig('no Wi-Fi to bind to is a failure without a socket', (rig, time) {
    rig.binder.result = BindResult.timeout;
    rig.connect();
    expect(rig.session.state.failure, LinkFailureKind.unreachable);
    expect(rig.network.transports, isEmpty);
  });

  _rig('a break reconnects once after 1 s, then gives up', (rig, time) {
    rig.connect();
    rig.network.transport.drop();
    time.settle();
    expect(rig.phase, LinkPhase.connecting);
    expect(rig.session.state.showsCockpit, isTrue);
    expect(rig.session.isStatusFresh, isFalse);
    rig.network.connectFailure = LinkFailureKind.timeout;
    time.advance(999);
    expect(rig.network.transports, hasLength(1));
    time.advance(1);
    expect(rig.network.transports, hasLength(2));
    time.advance(60000);
    expect(rig.network.transports, hasLength(2));
    expect(rig.phase, LinkPhase.failed);
    expect(rig.session.state.wasConnected, isTrue);
  });

  _rig('SAFE-1 and SAFE-4 also hold after reconnecting', (rig, time) {
    rig.connect();
    rig.press(ControlKind.joystick);
    time.advance(100);
    rig.network.transport.drop();
    time.advance(1500);
    expect(rig.phase, LinkPhase.ready);
    expect(rig.network.transports, hasLength(2));
    rig.keepPushing(ControlKind.joystick);
    time.advance(200);
    expect(rig.axes, (0, 0));
  });

  _rig('a break before the first status also gets one retry', (rig, time) {
    rig.robot.statusPaused = true;
    rig.connect();
    rig.network.transport.drop();
    time.advance(1000);
    rig.network.transport.drop();
    time.advance(5000);
    expect(rig.network.transports, hasLength(2));
    expect(rig.session.state.failure, LinkFailureKind.closed);
  });

  _rig('losing the Wi-Fi ends the session', (rig, time) {
    rig.connect();
    rig.press(ControlKind.arrows);
    time.advance(100);
    rig.binder.loseWifi();
    time.advance(5000);
    expect(rig.session.state.failure, LinkFailureKind.unreachable);
    expect(rig.network.transports, hasLength(1));
    expect(rig.axes, (0, 0));
    rig.binder.loseWifi();
    expect(rig.phase, LinkPhase.failed);
  });

  _rig('N-11 a silent attempt fails without a message', (rig, time) {
    rig.network.connectFailure = LinkFailureKind.timeout;
    rig.session.connect(DriveRig.endpoint, silent: true);
    time.advance(20000);
    expect(rig.states.first.isSilent, isTrue);
    expect(rig.phase, LinkPhase.disconnected);
    expect(rig.network.transports, hasLength(1));
    expect(rig.network.transport.timeout, const Duration(seconds: 1));
    expect(rig.binder.timeouts, [const Duration(seconds: 1)]);
  }, retryWindow: const Duration(seconds: 15));

  _rig('N-11 a silent attempt that works opens the cockpit', (rig, time) {
    rig.session.connect(DriveRig.endpoint, silent: true);
    time.advance(100);
    expect(rig.phase, LinkPhase.ready);
  });

  _rig('tapping Connect replaces a silent attempt', (rig, time) {
    rig.network.connectDelay = const Duration(milliseconds: 500);
    rig.session.connect(DriveRig.endpoint, silent: true);
    time.settle();
    rig.connect();
    expect(rig.session.state.isSilent, isFalse);
    time.advance(700);
    expect(rig.phase, LinkPhase.ready);
    expect(rig.network.transports.first.closed, isTrue);
  });

  _rig('iOS repeats the first attempt for 15 s', (rig, time) {
    rig.network.connectFailure = LinkFailureKind.unreachable;
    rig.connect();
    time.advance(14900);
    expect(rig.phase, LinkPhase.connecting);
    expect(rig.network.transports, hasLength(15));
    time.advance(1200);
    expect(rig.phase, LinkPhase.failed);
  }, retryWindow: const Duration(seconds: 15));

  _rig('iOS connects once the permission is given', (rig, time) {
    rig.network.connectFailure = LinkFailureKind.unreachable;
    rig.connect();
    time.advance(4500);
    rig.network.connectFailure = null;
    time.advance(1000);
    expect(rig.phase, LinkPhase.ready);
  }, retryWindow: const Duration(seconds: 15));

  _rig('practice mode needs no Wi-Fi', (rig, time) {
    rig.binder.result = BindResult.failed;
    rig.session.connect(
      const RobotEndpoint(host: '127.0.0.1', isPractice: true),
    );
    time.advance(100);
    expect(rig.phase, LinkPhase.ready);
    expect(rig.binder.timeouts, isEmpty);
    rig.binder.loseWifi();
    expect(rig.phase, LinkPhase.ready);
  });

  _rig('disposing closes everything', (rig, time) {
    rig.connect();
    rig.session.dispose();
    time.advance(1000);
    expect(rig.network.transport.closed, isTrue);
  });

  test('sound at the real robot starts from local port 8081', () {
    expect(const RobotEndpoint(host: 'x').localAudioPort, 8081);
    expect(const RobotEndpoint(host: 'x').audioPort, 8081);
  });
}
