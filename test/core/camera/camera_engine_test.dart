import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/camera/camera_link.dart';
import 'package:yapwheel/core/sim/robot_model.dart';

import '../../support/fake_time.dart';
import '../../support/fake_transport.dart';
import '../../support/scenes.dart';

class _Bench {
  _Bench(this.time, {bool withRobot = false}) {
    robot = RobotModel(time, frames: practiceFrames(count: 2));
    network = FakeNetwork(
      time,
      time.scheduler,
      model: withRobot ? robot : null,
    );
    link = DirectCameraLink(network.createCamera, time.scheduler)
      ..frames.listen(frames.add, onError: (Object e) => errors.add('$e'));
  }

  final FakeTime time;
  final frames = <Uint8List>[];
  final errors = <String>[];
  late final RobotModel robot;
  late final FakeNetwork network;
  late final DirectCameraLink link;

  void open() {
    link.open('robot', 8080);
    time.settle();
  }
}

void _bench(
  String name,
  void Function(_Bench bench) body, {
  bool withRobot = false,
}) => test(
  name,
  () => inFakeTime((time) {
    final bench = _Bench(time, withRobot: withRobot);
    body(bench);
    bench.link.dispose();
  }),
);

void main() {
  final small = [0xff, 0xd8, 1, 2, 3, 0xff, 0xd9];
  final newer = [0xff, 0xd8, 4, 5, 6, 0xff, 0xd9];

  _bench('F-11 delivers restored pictures from the robot', (bench) {
    bench.open();
    bench.time.advance(1000);
    expect(bench.frames.length, inInclusiveRange(19, 21));
    expect(bench.frames.first, practiceFrames(count: 1).single);
    expect(bench.errors, isEmpty);
  }, withRobot: true);

  _bench('F-11 of several pictures at once only the newest counts', (bench) {
    bench.open();
    bench.network.camera.deliver([...small, ...newer]);
    bench.time.settle();
    expect(bench.frames, [newer]);
  });

  _bench('F-13 reconnects 2 s after the end, again and again', (bench) {
    bench.open();
    for (var round = 1; round <= 5; round++) {
      expect(bench.network.cameras, hasLength(round));
      bench.network.camera.drop();
      bench.time.advance(1999);
      expect(bench.network.cameras, hasLength(round));
      bench.time.advance(1);
    }
    expect(bench.errors, hasLength(5));
  });

  _bench('F-13 no data for 2 s counts as a break', (bench) {
    bench.open();
    bench.time.advance(1900);
    bench.network.camera.deliver(small);
    bench.time.advance(1999);
    expect(bench.errors, isEmpty);
    bench.time.advance(1);
    expect(bench.errors.single, contains('No data'));
    expect(bench.network.camera.isListening, isFalse);
    bench.time.advance(2000);
    expect(bench.network.cameras, hasLength(2));
  });

  for (final status in [404, 500]) {
    _bench('HTTP $status is an error and tried again', (bench) {
      bench.network.cameraStatus = status;
      bench.open();
      expect(bench.errors.single, contains('$status'));
      bench.network.cameraStatus = null;
      bench.time.advance(2000);
      bench.network.camera.deliver(small);
      bench.time.settle();
      expect(bench.frames, [small]);
    });
  }

  _bench('an impossible length reconnects with a clean parser', (bench) {
    bench.open();
    bench.network.camera.deliver([
      ...ascii.encode('Content-Length: 3\r\n\r\n'),
      0xff,
      0xd8,
    ]);
    bench.time.settle();
    expect(bench.errors.single, contains('Invalid frame size'));
    bench.time.advance(2000);
    bench.network.camera.deliver(small);
    bench.time.settle();
    expect(bench.frames, [small]);
  });

  _bench('closing ends reading and reconnecting', (bench) {
    bench.open();
    bench.network.camera.drop();
    bench.time.advance(500);
    bench.link.close();
    bench.time.advance(10000);
    expect(bench.network.cameras, hasLength(1));
  });
}
