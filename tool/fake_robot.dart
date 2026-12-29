import 'dart:async';
import 'dart:io';

import 'package:yapwheel/core/protocol/protocol_constants.dart';
import 'package:yapwheel/core/sim/robot_model.dart';
import 'package:yapwheel/core/sim/robot_simulator.dart';
import 'package:yapwheel/platform/io/system_time.dart';

const _usage = '''
Pretends to be the robot, for development without one.

  dart run tool/fake_robot.dart [options]

  --lan           listen in the whole network, not only on this computer
  --free-ports    use any free ports instead of 2000, 8080 and 8081
  --battery=60    battery value, 0 to 255
  --fragment      cut messages into pieces
  --help
''';

Future<void> main(List<String> arguments) async {
  if (arguments.contains('--help')) return stdout.write(_usage);
  final files = Directory('assets/practice').listSync().whereType<File>();
  final images = files.where((file) => file.path.endsWith('.jpg')).toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  final model = RobotModel(
    SystemClock(),
    frames: [for (final image in images) image.readAsBytesSync()],
  );
  for (final argument in arguments) {
    if (argument.startsWith('--battery=')) {
      model.battery = int.parse(argument.split('=').last) & 0xff;
    }
  }
  final robot = RobotSimulator(model, const SystemScheduler())
    ..fragment = arguments.contains('--fragment');
  final free = arguments.contains('--free-ports');
  await robot.start(
    lan: arguments.contains('--lan'),
    controlPort: free ? 0 : RobotDefaults.controlPort,
    cameraPort: free ? 0 : RobotDefaults.cameraPort,
    audioPort: free ? 0 : RobotDefaults.audioPort,
  );
  stdout.writeln(
    'ready control=${robot.controlPort} camera=${robot.cameraPort} '
    'audio=${robot.audioPort}',
  );
  Timer.periodic(const Duration(seconds: 1), (_) => _report(model));
  await ProcessSignal.sigint.watch().first;
  await robot.close();
  exit(model.errors.isEmpty ? 0 : 1);
}

void _report(RobotModel model) => stdout.writeln(
  'packets=${model.commands.length} last=${model.lastCommand} '
  'audio=${model.audioPackets.length} errors=${model.errors.length} '
  '${model.errors.take(3).join(', ')}',
);
