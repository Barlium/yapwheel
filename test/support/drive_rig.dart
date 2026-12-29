import 'package:yapwheel/core/control/control_engine.dart';
import 'package:yapwheel/core/control/control_link.dart';
import 'package:yapwheel/core/control/control_session.dart';
import 'package:yapwheel/core/control/link_state.dart';
import 'package:yapwheel/core/input/drive_input.dart';
import 'package:yapwheel/core/ports/tilt_source.dart';
import 'package:yapwheel/core/sim/robot_model.dart';

import 'fake_platform.dart';
import 'fake_time.dart';
import 'fake_transport.dart';

/// Input, session and engine together against a robot in memory.
class DriveRig {
  DriveRig(this.time, {Duration retryWindow = Duration.zero}) {
    robot = RobotModel(time);
    network = FakeNetwork(time, time.scheduler, model: robot);
    input = DriveInput(onChange: () => session.push());
    session = ControlSession(
      link: DirectControlLink(
        (emit) => ControlEngine(
          createTransport: network.createTransport,
          clock: time,
          scheduler: time.scheduler,
          emit: emit,
        ),
      ),
      binder: binder,
      clock: time,
      scheduler: time.scheduler,
      retryWindow: retryWindow,
      command: () => input.command,
      onTelemetry: () => telemetryCount++,
      onState: (state) {
        states.add(state);
        input.enabled = state.phase == LinkPhase.ready;
      },
    );
  }

  static const endpoint = RobotEndpoint(host: '127.0.0.1');

  final FakeTime time;
  final binder = FakeNetworkBinder();
  final states = <LinkState>[];
  int telemetryCount = 0;
  late final RobotModel robot;
  late final FakeNetwork network;
  late final DriveInput input;
  late final ControlSession session;

  LinkPhase get phase => session.state.phase;
  (int, int) get axes =>
      (robot.lastCommand!.throttle, robot.lastCommand!.steering);

  void connect() {
    session.connect(endpoint);
    time.settle();
  }

  /// Full speed ahead with one of the three controls.
  void press(ControlKind kind, {int pointer = 1}) {
    switch (kind) {
      case ControlKind.joystick:
        input.stickDown(pointer, 0, -1);
      case ControlKind.arrows:
        input.arrowDown(pointer, DriveDirection.forward);
      case ControlKind.tilt:
        input.tiltDown(pointer);
        holdTilt();
    }
  }

  /// Keeps a finger that is already down pushing.
  void keepPushing(ControlKind kind, {int pointer = 1}) {
    switch (kind) {
      case ControlKind.joystick:
        input.stickMove(pointer, 0, -.99);
      case ControlKind.arrows:
        break;
      case ControlKind.tilt:
        holdTilt();
    }
  }

  void holdTilt() {
    input.tiltReading(const TiltReading(0, 9.8, 0), 0);
    for (var i = 0; i < 30; i++) {
      input.tiltReading(const TiltReading(0, 6, 7.7), 0);
    }
  }
}

enum ControlKind { joystick, arrows, tilt }
