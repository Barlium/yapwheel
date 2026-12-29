import 'dart:typed_data';

import 'byte_queue.dart';
import 'protocol_constants.dart';

/// One 22-byte status message from the robot.
class RobotStatus {
  RobotStatus(this.bytes);

  final Uint8List bytes;

  /// Raw battery byte. Can be nonsense, see `BatteryEstimate`.
  int get battery => bytes[StatusLayout.batteryIndex];

  /// Raw Wi-Fi byte. Valid values are 0 to 6.
  int get wifi => bytes[StatusLayout.wifiIndex];

  bool get hasValidBattery => battery <= StatusLayout.maxBattery;
  bool get hasValidWifi => wifi <= StatusLayout.maxWifi;
}

/// Finds status messages in a TCP stream that splits and joins them freely.
class StatusParser {
  final _buffer = ByteQueue();

  List<RobotStatus> feed(List<int> data) {
    _buffer.add(data);
    final found = <RobotStatus>[];
    while (true) {
      final start = _buffer.indexOf(StatusLayout.startMark);
      if (start < 0) {
        _buffer.clear();
        return found;
      }
      _buffer.drop(start);
      if (_buffer.length < StatusLayout.size) return found;
      if (_buffer[StatusLayout.size - 1] != StatusLayout.endMark) {
        // The start mark was ordinary data. Look again one byte later.
        _buffer.drop(1);
        continue;
      }
      found.add(RobotStatus(_buffer.copy(0, StatusLayout.size)));
      _buffer.drop(StatusLayout.size);
    }
  }
}
