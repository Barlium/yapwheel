import 'dart:io';

import 'package:flutter/services.dart';

import '../core/control/link_state.dart';
import '../core/ports/practice_robot.dart';
import '../core/sim/robot_model.dart';
import '../core/sim/robot_simulator.dart';
import 'io/system_time.dart';

/// N-09: the simulator in the same process, reachable only on this device.
class SimulatedRobot implements PracticeRobot {
  SimulatedRobot();

  static const _frameCount = 32;

  /// Nobody looks at old packets here, so they must not pile up.
  static const _historyLength = 8;

  RobotSimulator? _robot;

  @override
  Future<RobotEndpoint> start() async {
    await stop();
    final model = RobotModel(
      SystemClock(),
      frames: [
        for (var i = 0; i < _frameCount; i++)
          Uint8List.sublistView(
            await rootBundle.load(
              'assets/practice/room_${'$i'.padLeft(2, '0')}.jpg',
            ),
          ),
      ],
      historyLength: _historyLength,
    );
    final robot = RobotSimulator(model, const SystemScheduler());
    try {
      await robot.start();
    } on SocketException catch (error) {
      throw PracticeException('$error');
    }
    _robot = robot;
    return RobotEndpoint(
      host: InternetAddress.loopbackIPv4.address,
      controlPort: robot.controlPort,
      cameraPort: robot.cameraPort,
      audioPort: robot.audioPort,
      localAudioPort: 0,
      isPractice: true,
    );
  }

  @override
  Future<void> stop() async {
    final robot = _robot;
    _robot = null;
    await robot?.close();
  }
}
