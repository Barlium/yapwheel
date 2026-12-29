import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/platform/simulated_robot.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('N-09 the practice robot listens only on this device', () async {
    final robot = SimulatedRobot();
    final first = await robot.start();
    expect(first.host, '127.0.0.1');
    expect((first.isPractice, first.localAudioPort), (true, 0));
    expect({
      first.controlPort,
      first.cameraPort,
      first.audioPort,
    }, hasLength(3));
    // Starting again replaces the old one, stopping twice does no harm.
    await robot.start();
    await robot.stop();
    await robot.stop();
  });
}
