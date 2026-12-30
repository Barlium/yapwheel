import 'dart:async';
import 'dart:typed_data';

import 'package:yapwheel/core/audio/import_run.dart';
import 'package:yapwheel/core/audio/wav.dart';
import 'package:yapwheel/core/control/link_state.dart';
import 'package:yapwheel/core/ports/audio_decoder.dart';
import 'package:yapwheel/core/ports/gateways.dart';
import 'package:yapwheel/core/ports/network_binder.dart';
import 'package:yapwheel/core/ports/permission_gate.dart';
import 'package:yapwheel/core/ports/practice_robot.dart';
import 'package:yapwheel/core/ports/stores.dart';
import 'package:yapwheel/core/ports/tilt_source.dart';

class FakeNetworkBinder implements NetworkBinder {
  BindResult result = BindResult.bound;
  bool canOpenSettings = true;

  /// Set to keep [bind] waiting.
  Completer<BindResult>? pending;
  final timeouts = <Duration>[];
  int released = 0;
  int settingsOpened = 0;
  final _lost = StreamController<void>.broadcast(sync: true);

  void loseWifi() => _lost.add(null);

  @override
  Future<BindResult> bind(Duration timeout) async {
    timeouts.add(timeout);
    return pending?.future ?? result;
  }

  @override
  Stream<void> get lost => _lost.stream;

  @override
  Future<void> release() async => released++;

  @override
  Future<bool> openWifiSettings() async {
    settingsOpened++;
    return canOpenSettings;
  }
}

class FakeTiltSource implements TiltSource {
  final _readings = StreamController<TiltReading>.broadcast(sync: true);
  bool missing = false;
  int turns = 0;

  bool get isListening => _readings.hasListener;

  void tilt(TiltReading reading) => _readings.add(reading);

  @override
  Stream<TiltReading> get readings =>
      missing ? Stream.error(StateError('no sensor')) : _readings.stream;

  @override
  Future<int> quarterTurns() async => turns;
}

/// Writes down what the phone would have done.
class FakeDevice implements Haptics, WakeLock, ScreenMode {
  final log = <String>[];
  bool awake = false;
  bool isImmersive = false;

  @override
  void light() => log.add('light');

  @override
  void medium() => log.add('medium');

  @override
  void warning() => log.add('warning');

  @override
  Future<void> enable() async => awake = true;

  @override
  Future<void> disable() async => awake = false;

  @override
  Future<void> immersive({required bool enabled}) async =>
      isImmersive = enabled;
}

class FakeSettingsStore implements SettingsStore {
  FakeSettingsStore([Map<String, Object?>? values]) : values = {...?values};

  final Map<String, Object?> values;
  final writes = <String>[];
  bool fails = false;

  @override
  Future<Map<String, Object?>> load() async {
    if (fails) throw const StorageException(detail: 'fake');
    return values;
  }

  @override
  Future<void> write(String key, Object value) async {
    if (fails) throw const StorageException(full: true, detail: 'fake');
    writes.add(key);
    values[key] = value;
  }
}

class FakePermissionGate implements PermissionGate {
  PermissionResult state = PermissionResult.granted;

  /// What the user answers when asked.
  PermissionResult answer = PermissionResult.granted;
  final log = <String>[];

  @override
  Future<PermissionResult> microphone() async => state;

  @override
  Future<PermissionResult> requestMicrophone() async {
    log.add('request');
    return state = answer;
  }

  @override
  Future<void> openAppSettings() async => log.add('settings');
}

/// Gallery, file picker, sharing and browser.
class FakeGateways
    implements GallerySink, FilePickerGateway, ShareGateway, UrlOpener {
  final photos = <Uint8List>[];
  GalleryFailure? galleryFailure;

  /// Null means that the user cancels.
  PickedFile? file;
  final shared = <String>[];
  final opened = <Uri>[];
  bool works = true;

  void offer(String name, Uint8List bytes, {int? size}) => file = PickedFile(
    name: name,
    size: size ?? bytes.length,
    read: () async => bytes,
  );

  @override
  Future<void> saveJpeg(Uint8List jpeg) async {
    if (galleryFailure case final failure?) throw GalleryException(failure);
    photos.add(jpeg);
  }

  @override
  Future<PickedFile?> pickSound() async => file;

  @override
  Future<bool> shareText(String text, {required String subject}) async {
    if (works) shared.add(text);
    return works;
  }

  @override
  Future<bool> open(Uri url) async {
    if (works) opened.add(url);
    return works;
  }
}

/// Decodes when the test says so.
class FakeAudioDecoder implements AudioDecoder {
  ImportRun? run;
  var _answer = Completer<Uint8List>();

  void finish(Uint8List wav) => _answer.complete(wav);
  void fail(WavProblem problem) => _answer.completeError(WavException(problem));

  @override
  Future<Uint8List> decode(
    Uint8List file,
    ImportRun run, {
    required Duration limit,
  }) {
    this.run = run;
    _answer = Completer();
    return _answer.future;
  }
}

class FakeSoundStore implements SoundStore {
  String? index;
  final files = <String, Uint8List>{};

  /// Thrown by every coming call.
  StorageException? failure;

  void _check() {
    if (failure case final failure?) throw failure;
  }

  @override
  Future<String?> readIndex() async {
    _check();
    return index;
  }

  @override
  Future<void> writeIndex(String json) async {
    _check();
    index = json;
  }

  @override
  Future<Uint8List> read(String id) async {
    _check();
    return files[id] ?? (throw const StorageException(detail: 'missing'));
  }

  @override
  Future<void> write(String id, Uint8List wav) async {
    _check();
    files[id] = wav;
  }

  @override
  Future<void> delete(String id) async {
    _check();
    files.remove(id);
  }
}

/// Leads to the robot in memory.
class FakePracticeRobot implements PracticeRobot {
  bool works = true;
  bool isRunning = false;

  @override
  Future<RobotEndpoint> start() async {
    if (!works) throw const PracticeException('fake');
    isRunning = true;
    return const RobotEndpoint(
      host: '127.0.0.1',
      localAudioPort: 0,
      isPractice: true,
    );
  }

  @override
  Future<void> stop() async => isRunning = false;
}
