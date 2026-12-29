import 'dart:convert';
import 'dart:typed_data';

import 'byte_queue.dart';
import 'protocol_constants.dart';

/// The camera stream cannot be read any further. Reconnecting helps.
class CameraStreamException implements Exception {
  const CameraStreamException(this.message);

  final String message;

  @override
  String toString() => 'CameraStreamException: $message';
}

/// Cuts JPEG frames out of an endless HTTP stream.
class FrameParser {
  static final _contentLength = RegExp(
    r'^content-length:\s*(\d+)\s*$',
    caseSensitive: false,
    multiLine: true,
  );

  final _pending = ByteQueue();

  /// Where to continue looking for the end of a frame without a length.
  int _endSearch = 0;

  /// Complete frames in [chunk], oldest first.
  List<Uint8List> feed(List<int> chunk) {
    _pending.add(chunk);
    final frames = <Uint8List>[];
    while (true) {
      final start = _pending.indexOfPair(0xff, 0xd8);
      if (start < 0) {
        final extra = _pending.length - CameraLimits.maxHeaderBytes;
        if (extra > 0) _pending.drop(extra);
        return frames;
      }
      final end = _frameEnd(start);
      if (end == null) return frames;
      frames.add(_pending.copy(start, end));
      _pending.drop(end);
      _endSearch = 0;
    }
  }

  int? _frameEnd(int start) {
    final size = _announcedSize(start);
    if (size == null) return _endByMark(start);
    if (size < CameraLimits.minFrameBytes ||
        size > CameraLimits.maxFrameBytes) {
      throw CameraStreamException('Invalid frame size $size');
    }
    final end = start + size;
    return _pending.length < end ? null : end;
  }

  int? _announcedSize(int start) {
    final headers = latin1.decode(_pending.view(0, start));
    final matches = _contentLength.allMatches(headers);
    if (matches.isEmpty) return null;
    // Too many digits for an int is just as invalid as a huge number.
    return int.tryParse(matches.last[1]!) ?? CameraLimits.maxFrameBytes + 1;
  }

  int? _endByMark(int start) {
    final from = _endSearch > start + 2 ? _endSearch : start + 2;
    final mark = _pending.indexOfPair(0xff, 0xd9, from);
    if (mark >= 0) return mark + 2;
    if (_pending.length - start > CameraLimits.maxFrameBytes) {
      throw const CameraStreamException('Frame exceeds the size limit');
    }
    // The last byte may be the first half of the mark.
    _endSearch = _pending.length - 1;
    return null;
  }
}
