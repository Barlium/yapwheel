import 'dart:convert';
import 'dart:typed_data';

import '../ports/time.dart';
import '../protocol/camera_frame.dart';
import '../protocol/control_packet.dart';
import '../protocol/protocol_constants.dart';

/// A drive command as the robot received it.
class ReceivedCommand {
  const ReceivedCommand(this.time, this.throttle, this.steering);

  final Duration time;
  final int throttle;
  final int steering;

  bool get isNeutral => throttle == 0 && steering == 0;

  @override
  String toString() => '$throttle/$steering @${time.inMilliseconds}ms';
}

/// Behaves like the robot, without any network. Counts everything a real robot
/// would not understand in [errors].
class RobotModel {
  RobotModel(this._clock, {this.frames = const [], this.historyLength});

  static const statusInterval = Duration(milliseconds: 200);
  static const cameraInterval = Duration(milliseconds: 50);
  static const boundary = 'frame';

  /// Sound may arrive this many packets early before it counts as an error.
  static const _audioLead = 3;
  static const _audioPause = Duration(milliseconds: 400);

  final MonotonicClock _clock;

  /// JPEGs in a circle around the robot. Steering turns through them.
  final List<Uint8List> frames;

  /// How many packets it remembers. Null keeps all of them, for tests.
  final int? historyLength;

  final commands = <ReceivedCommand>[];
  final audioTimes = <Duration>[];
  final audioPackets = <Uint8List>[];
  final errors = <String>[];

  int battery = 60;
  int wifi = 5;

  /// Stops sending status messages.
  bool statusPaused = false;

  /// Puts wrong bytes in front of every status message.
  bool noisyStatus = false;
  bool cameraFrozen = false;

  /// Destroys every second camera frame.
  bool brokenFrames = false;
  bool sendContentLength = true;

  final _incoming = <int>[];
  double _heading = 0;
  int _frameCount = 0;
  Duration _audioStart = Duration.zero;
  int _audioCount = 0;

  ReceivedCommand? get lastCommand => commands.isEmpty ? null : commands.last;

  /// A new connection starts without leftovers of the old one.
  void connected() => _incoming.clear();

  void receiveControl(List<int> bytes) {
    _incoming.addAll(bytes);
    while (_incoming.length >= ControlLayout.size) {
      _handlePacket(Uint8List.fromList(_incoming.sublist(0, 22)));
      _incoming.removeRange(0, ControlLayout.size);
    }
  }

  void _handlePacket(Uint8List packet) {
    if (packet[0] != ControlLayout.startMark ||
        packet[1] != ControlLayout.version ||
        packet[ControlLayout.size - 1] != ControlLayout.endMark) {
      errors.add('control marks');
      return;
    }
    if (packet[ControlLayout.checksumIndex] != packetChecksum(packet)) {
      errors.add('control checksum');
      return;
    }
    final command = ReceivedCommand(
      _clock.elapsed,
      decodeAxis(packet[ControlLayout.throttleIndex]),
      decodeAxis(packet[ControlLayout.steeringIndex]),
    );
    final previous = lastCommand;
    if (previous != null) {
      final seconds = (command.time - previous.time).inMicroseconds / 1e6;
      _heading += previous.steering / ControlLayout.maxAxis * seconds;
    }
    commands.add(command);
    _forget(commands);
  }

  void _forget(List<Object> history) {
    final limit = historyLength;
    if (limit != null && history.length > limit) history.removeAt(0);
  }

  /// Next status message, or null while the robot is silent.
  Uint8List? nextStatus() {
    if (statusPaused) return null;
    final status = Uint8List(StatusLayout.size);
    status[0] = StatusLayout.startMark;
    status[1] = 1;
    status[StatusLayout.batteryIndex] = battery;
    status[StatusLayout.wifiIndex] = wifi;
    status[StatusLayout.size - 1] = StatusLayout.endMark;
    if (!noisyStatus) return status;
    return Uint8List.fromList([0x00, StatusLayout.startMark, 7, ...status]);
  }

  /// Next part of the camera stream, or null while the picture is frozen.
  Uint8List? nextCameraPart() {
    if (cameraFrozen || frames.isEmpty) return null;
    const turnsPerSecond = .25;
    final position = _heading * turnsPerSecond * frames.length;
    final frame = scrambleCameraFrame(frames[position.floor() % frames.length]);
    _frameCount++;
    if (brokenFrames && _frameCount.isEven) {
      frame.fillRange(2, frame.length - 6, 0);
    }
    final length = sendContentLength
        ? 'Content-Length: ${frame.length}\r\n'
        : '';
    final header = '--$boundary\r\nContent-Type: image/jpeg\r\n$length\r\n';
    return Uint8List.fromList([
      ...ascii.encode(header),
      ...frame,
      ...ascii.encode('\r\n'),
    ]);
  }

  void receiveAudio(Uint8List packet) {
    final now = _clock.elapsed;
    if (packet.length != AudioFormat.packetBytes) {
      errors.add('audio packet of ${packet.length} bytes');
    }
    final isNewStream =
        audioTimes.isEmpty || now - audioTimes.last > _audioPause;
    if (isNewStream) {
      _audioStart = now;
      _audioCount = 0;
    }
    _audioCount++;
    final due = (now - _audioStart).inMicroseconds / AudioFormat.packetMicros;
    if (_audioCount - 1 > due + _audioLead) errors.add('audio too fast');
    audioTimes.add(now);
    audioPackets.add(packet);
    _forget(audioTimes);
    _forget(audioPackets);
  }
}
