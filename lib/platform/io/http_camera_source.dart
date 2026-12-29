import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import '../../core/ports/camera_source.dart';
import '../../core/protocol/frame_parser.dart';

class HttpCameraSource implements CameraSource {
  static CameraSource create() => HttpCameraSource();

  @override
  Stream<Uint8List> open(String host, int port) {
    final client = HttpClient()..autoUncompress = false;
    StreamSubscription<List<int>>? body;
    late final StreamController<Uint8List> output;

    Future<void> connect() async {
      try {
        final request = await client.get(host, port, '/');
        final response = await request.close();
        if (output.isClosed) return;
        if (response.statusCode != HttpStatus.ok) {
          throw CameraStreamException('HTTP ${response.statusCode}');
        }
        body = response.listen(
          (data) => output.add(data is Uint8List ? data : .fromList(data)),
          onError: output.addError,
          onDone: output.close,
        );
      } on Object catch (error, stack) {
        if (output.isClosed) return;
        output.addError(error, stack);
        await output.close();
      }
    }

    output = StreamController<Uint8List>(
      onListen: () => unawaited(connect()),
      onCancel: () {
        client.close(force: true);
        unawaited(body?.cancel());
        unawaited(output.close());
      },
    );
    return output.stream;
  }
}
