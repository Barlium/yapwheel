/// Every number of the robot's protocol and every time limit, in one place.
library;

abstract final class RobotDefaults {
  static const host = '192.168.10.123';
  static const controlPort = 2000;
  static const cameraPort = 8080;

  /// The robot expects source and destination port to be the same.
  static const audioPort = 8081;
}

/// Layout of the 22-byte packet sent to the robot.
abstract final class ControlLayout {
  static const size = 22;
  static const startMark = 0xaa;
  static const version = 0x01;
  static const steeringIndex = 7;
  static const throttleIndex = 9;
  static const checksumIndex = 20;
  static const endMark = 0xbb;
  static const maxAxis = 31;
}

/// Layout of the 22-byte packet received from the robot.
abstract final class StatusLayout {
  static const size = 22;
  static const startMark = 0xee;
  static const batteryIndex = 2;
  static const wifiIndex = 3;
  static const endMark = 0xdd;
  static const maxBattery = 100;
  static const maxWifi = 6;
}

abstract final class ControlTiming {
  static const connectTimeout = Duration(seconds: 3);

  /// A packet is sent at least this often, even when standing still.
  static const keepAlive = Duration(milliseconds: 150);

  /// Changed axes are sent at most this often. Neutral never waits.
  static const minimumGap = Duration(milliseconds: 40);
  static const statusTimeout = Duration(seconds: 2);
  static const heartbeatTimeout = Duration(milliseconds: 750);
  static const heartbeatInterval = Duration(milliseconds: 40);
  static const slowStatusHint = Duration(seconds: 5);
  static const reconnectDelay = Duration(seconds: 1);
  static const autoConnectTimeout = Duration(seconds: 1);

  /// iOS rejects connections while its local network prompt is open.
  static const localNetworkRetryWindow = Duration(seconds: 15);
  static const localNetworkRetryDelay = Duration(seconds: 1);
  static const networkBindTimeout = Duration(seconds: 5);
}

abstract final class CameraLimits {
  static const maxFrameBytes = 2 * 1024 * 1024;
  static const minFrameBytes = 4;
  static const maxHeaderBytes = 8192;
  static const maxPixels = 4096 * 2160;
  static const timeout = Duration(seconds: 2);
  static const reconnectDelay = Duration(seconds: 2);
  static const frozenAfter = Duration(seconds: 2);
}

abstract final class AudioFormat {
  static const sampleRate = 11025;
  static const samplesPerPacket = 640;
  static const packetBytes = samplesPerPacket * 2;

  /// 640 samples at 11,025 Hz: 58.05 ms.
  static const packetMicros = samplesPerPacket * 1000000 / sampleRate;

  /// Requested from the microphone.
  static const microphoneRate = 44100;
}

abstract final class SoundLimits {
  static const maxRecording = Duration(seconds: 30);
  static const minRecording = Duration(milliseconds: 300);
  static const maxImport = Duration(seconds: 60);
  static const maxImportBytes = 50 * 1024 * 1024;
  static const minRate = 8000;
  static const maxRate = 96000;
}
