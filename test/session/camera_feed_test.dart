import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/camera/camera_link.dart';
import 'package:yapwheel/core/ports/time.dart';
import 'package:yapwheel/session/camera_feed.dart';

import '../support/scenes.dart';

class FakeCameraLink implements CameraLink {
  final _frames = StreamController<Uint8List>.broadcast(sync: true);
  int opened = 0;
  int closed = 0;

  void deliver(Uint8List jpeg) => _frames.add(jpeg);
  void fail(String message) => _frames.addError(message);

  @override
  Stream<Uint8List> get frames => _frames.stream;
  @override
  void open(String host, int port) => opened++;
  @override
  void close() => closed++;
  @override
  Future<void> dispose() => _frames.close();
}

class ManualClock implements MonotonicClock {
  @override
  Duration elapsed = Duration.zero;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final pictures = practiceFrames(count: 3);
  late FakeCameraLink link;
  late ManualClock clock;
  late CameraFeed feed;

  setUp(() {
    link = FakeCameraLink();
    clock = ManualClock();
    feed = CameraFeed(link: link, clock: clock)..open('robot', 1);
  });
  tearDown(() => feed.dispose());

  Future<void> decoded(int count) async {
    var seen = 0;
    final done = Completer<void>();
    void listener() {
      if (++seen == count) done.complete();
    }

    feed.image.addListener(listener);
    await done.future.timeout(const Duration(seconds: 5));
    feed.image.removeListener(listener);
  }

  test('F-11 skips pictures that arrive while decoding', () async {
    final done = decoded(2);
    pictures.forEach(link.deliver);
    await done;
    expect(feed.lastJpeg, same(pictures[2]));
    expect(feed.framesPerSecond, 2);
    expect(feed.image.value!.width, 640);
    clock.elapsed = const Duration(milliseconds: 1500);
    expect(feed.framesPerSecond, 0);
  });

  test('a broken picture is skipped, the next one shows', () async {
    final done = decoded(1);
    link.deliver(Uint8List.fromList([0xff, 0xd8, 0, 0, 0xff, 0xd9]));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(feed.image.value, isNull);
    expect(feed.lastError, isNotEmpty);
    link.deliver(pictures[0]);
    await done;
    expect(feed.image.value, isNotNull);
  });

  test('a picture above 4096 x 2160 is refused before decoding', () async {
    // Raises the size in the header (SOF segment) of a real JPEG.
    final huge = Uint8List.fromList(pictures[0]);
    for (var i = 0; i < huge.length - 9; i++) {
      if (huge[i] == 0xff && (huge[i + 1] == 0xc0 || huge[i + 1] == 0xc2)) {
        huge.setAll(i + 5, [0x20, 0x00, 0x20, 0x00]);
        break;
      }
    }
    await expectLater(decodeCameraJpeg(huge), throwsFormatException);
  });

  test('F-12 frozen after more than 2 s', () async {
    expect(feed.frozenFor, isNull);
    expect(feed.isMissing, isFalse);
    clock.elapsed = const Duration(milliseconds: 2001);
    expect(feed.isMissing, isTrue);
    final done = decoded(1);
    link.deliver(pictures[0]);
    await done;
    expect(feed.isMissing, isFalse);
    clock.elapsed += const Duration(seconds: 2);
    expect(feed.frozenFor, isNull);
    clock.elapsed += const Duration(milliseconds: 1);
    expect(feed.frozenFor, const Duration(milliseconds: 2001));
  });

  test('closing forgets the picture, also one still decoding', () async {
    link.deliver(pictures[0]);
    feed.close();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(feed.image.value, isNull);
    expect(feed.lastJpeg, isNull);
    link.deliver(pictures[0]);
    link.fail('late');
    expect(feed.lastError, 'late');
  });

  test('the fixtures of the practice room exist', () {
    expect(Directory('assets/practice').listSync(), hasLength(32));
  });
}
