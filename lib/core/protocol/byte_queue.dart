import 'dart:math';
import 'dart:typed_data';

/// Growing buffer that drops bytes from the front without copying each time.
class ByteQueue {
  Uint8List _data = Uint8List(4096);
  int _start = 0;
  int _end = 0;

  int get length => _end - _start;

  int operator [](int index) => _data[_start + index];

  void add(List<int> bytes) {
    if (_end + bytes.length > _data.length) _makeRoom(bytes.length);
    _data.setAll(_end, bytes);
    _end += bytes.length;
  }

  /// Copies [start] to [end], so later changes cannot reach the result.
  Uint8List copy(int start, int end) => Uint8List.fromList(view(start, end));

  /// Only valid until the next [add].
  Uint8List view(int start, int end) =>
      Uint8List.sublistView(_data, _start + start, _start + end);

  void drop(int count) {
    _start += count;
    if (_start == _end) clear();
  }

  void clear() => _start = _end = 0;

  /// First position of [first] followed by [second], or -1.
  int indexOfPair(int first, int second, [int from = 0]) {
    for (var i = _start + from; i + 1 < _end; i++) {
      if (_data[i] == first && _data[i + 1] == second) return i - _start;
    }
    return -1;
  }

  /// First position of [byte], or -1.
  int indexOf(int byte) {
    final index = _data.indexOf(byte, _start);
    return index < 0 || index >= _end ? -1 : index - _start;
  }

  void _makeRoom(int extra) {
    final needed = length + extra;
    final target = needed > _data.length
        ? Uint8List(max(needed, _data.length * 2))
        : _data;
    target.setRange(0, length, _data, _start);
    _end = length;
    _start = 0;
    _data = target;
  }
}
