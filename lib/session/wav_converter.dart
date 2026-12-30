import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import '../core/audio/import_run.dart';
import '../core/audio/wav.dart';

/// Turns a WAV file into the robot's samples and reports to the run.
typedef WavConverter = Future<Uint8List> Function(
  Uint8List file,
  ImportRun run,
);

/// Converting a long file takes a moment and must not freeze driving. The
/// isolate ends at once when the user stops the import.
Future<Uint8List> convertWavInIsolate(Uint8List file, ImportRun run) async {
  final port = ReceivePort();
  final isolate = await Isolate.spawn(_convert, (
    file,
    port.sendPort,
  ), onError: port.sendPort);
  unawaited(
    run.whenCancelled.then((_) {
      isolate.kill(priority: Isolate.immediate);
      port.close();
    }),
  );
  await for (final message in port) {
    switch (message) {
      case final double share:
        run.report(share);
      case final Uint8List samples:
        return samples;
      case final WavProblem problem:
        throw WavException(problem);
      default:
        throw const WavException(WavProblem.broken);
    }
  }
  throw const ImportCancelled();
}

void _convert((Uint8List, SendPort) job) {
  final (file, port) = job;
  try {
    Isolate.exit(port, importWav(file, onProgress: port.send));
  } on WavException catch (error) {
    Isolate.exit(port, error.problem);
  }
}
