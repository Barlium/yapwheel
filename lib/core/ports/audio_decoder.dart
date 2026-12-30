import 'dart:typed_data';

import '../audio/import_run.dart';

/// Turns other audio formats into WAV, as far as the phone knows them.
abstract interface class AudioDecoder {
  /// A mono WAV file of at most [limit]. Throws a `WavException`, a
  /// `StorageException`, or [ImportCancelled] after [run] was stopped.
  Future<Uint8List> decode(
    Uint8List file,
    ImportRun run, {
    required Duration limit,
  });
}
