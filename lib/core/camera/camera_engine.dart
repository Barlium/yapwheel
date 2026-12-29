import 'dart:async';
import 'dart:typed_data';

import '../ports/camera_source.dart';
import '../ports/time.dart';
import '../protocol/camera_frame.dart';
import '../protocol/frame_parser.dart';
import '../protocol/protocol_constants.dart';

/// Reads the camera stream, restores the newest frame and reconnects forever.
/// Knows nothing about driving, so a broken camera never blocks it.
class CameraEngine {
  CameraEngine({
    required this.createSource,
    required this.scheduler,
    required this.onFrame,
    required this.onError,
  });

  final CameraSourceFactory createSource;
  final Scheduler scheduler;

  /// A complete JPEG as the camera took it.
  final void Function(Uint8List jpeg) onFrame;
  final void Function(String message) onError;

  StreamSubscription<Uint8List>? _stream;
  ScheduledTask? _silence;
  ScheduledTask? _reconnect;
  late FrameParser _parser;

  void open(String host, int port) {
    close();
    _parser = FrameParser();
    void failed(Object error) {
      close();
      onError('$error');
      _reconnect = scheduler.after(
        CameraLimits.reconnectDelay,
        () => open(host, port),
      );
    }

    // One limit for both: connecting and reading.
    void expectData() {
      _silence?.cancel();
      _silence = scheduler.after(
        CameraLimits.timeout,
        () => failed(const CameraStreamException('No data for 2 s')),
      );
    }

    expectData();
    _stream = createSource()
        .open(host, port)
        .listen(
          (chunk) {
            expectData();
            try {
              _receive(chunk);
            } on CameraStreamException catch (error) {
              failed(error);
            }
          },
          onError: failed,
          onDone: () => failed(const CameraStreamException('Stream ended')),
          cancelOnError: true,
        );
  }

  void close() {
    _silence?.cancel();
    _reconnect?.cancel();
    unawaited(_stream?.cancel());
    _stream = null;
  }

  void _receive(Uint8List chunk) {
    final frames = _parser.feed(chunk);
    if (frames.isNotEmpty) onFrame(cleanCameraFrame(frames.last));
  }
}
