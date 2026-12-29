import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

import '../core/camera/camera_link.dart';
import '../core/ports/time.dart';
import '../core/protocol/protocol_constants.dart';

/// Decodes the newest camera frame and keeps it ready for the screen.
class CameraFeed {
  CameraFeed({required this.link, required this.clock}) {
    _frames = link.frames.listen(
      _receive,
      onError: (Object error) => lastError = '$error',
    );
  }

  final CameraLink link;
  final MonotonicClock clock;
  final _image = ValueNotifier<ui.Image?>(null);
  final _times = <Duration>[];
  late final StreamSubscription<Uint8List> _frames;
  Uint8List? _waiting;
  bool _decoding = false;

  /// Changes with every [close], so a late picture cannot come back.
  int _run = 0;

  /// The picture on the screen. Belongs to this object.
  ValueListenable<ui.Image?> get image => _image;

  /// The JPEG behind [image], as the camera took it.
  Uint8List? lastJpeg;
  Duration? lastFrameAt;
  Duration? _openedAt;
  String lastError = '';
  bool isOpen = false;

  void open(String host, int port) {
    isOpen = true;
    _openedAt = clock.elapsed;
    link.open(host, port);
  }

  void close() {
    link.close();
    isOpen = false;
    _run++;
    _waiting = null;
    lastJpeg = null;
    lastFrameAt = null;
    _times.clear();
    _show(null);
  }

  /// How long the picture has been standing still, null while it is live or
  /// before the first one.
  Duration? get frozenFor {
    final at = lastFrameAt;
    if (at == null) return null;
    final age = clock.elapsed - at;
    return age > CameraLimits.frozenAfter ? age : null;
  }

  /// No picture yet although the camera should have started.
  bool get isMissing {
    final opened = _openedAt;
    return isOpen &&
        lastFrameAt == null &&
        opened != null &&
        clock.elapsed - opened > CameraLimits.frozenAfter;
  }

  int get framesPerSecond {
    final since = clock.elapsed - const Duration(seconds: 1);
    _times.removeWhere((time) => time < since);
    return _times.length;
  }

  Future<void> dispose() async {
    unawaited(_frames.cancel());
    close();
    _image.dispose();
    await link.dispose();
  }

  void _receive(Uint8List jpeg) {
    if (!isOpen) return;
    // A picture that still waits is outdated now.
    _waiting = jpeg;
    if (!_decoding) unawaited(_decodeWaiting());
  }

  Future<void> _decodeWaiting() async {
    _decoding = true;
    for (var jpeg = _waiting; jpeg != null; jpeg = _waiting) {
      _waiting = null;
      final run = _run;
      try {
        final image = await decodeCameraJpeg(jpeg);
        if (run != _run) {
          image.dispose();
          continue;
        }
        lastJpeg = jpeg;
        lastFrameAt = clock.elapsed;
        _times.add(clock.elapsed);
        if (_times.length > 120) _times.removeAt(0);
        _show(image);
      } on Object catch (error) {
        // A broken picture is skipped, the stream goes on.
        lastError = '$error';
      }
    }
    _decoding = false;
  }

  void _show(ui.Image? next) {
    final previous = _image.value;
    _image.value = next;
    // Widgets hold their own handle, this one is no longer needed.
    previous?.dispose();
  }
}

/// Checks the size before spending memory on the pixels.
Future<ui.Image> decodeCameraJpeg(Uint8List jpeg) async {
  final buffer = await ui.ImmutableBuffer.fromUint8List(jpeg);
  ui.ImageDescriptor? descriptor;
  ui.Codec? codec;
  try {
    descriptor = await ui.ImageDescriptor.encoded(buffer);
    if (descriptor.width * descriptor.height > CameraLimits.maxPixels) {
      throw FormatException(
        'Picture too large: ${descriptor.width} x ${descriptor.height}',
      );
    }
    codec = await descriptor.instantiateCodec();
    return (await codec.getNextFrame()).image;
  } finally {
    codec?.dispose();
    descriptor?.dispose();
    buffer.dispose();
  }
}
