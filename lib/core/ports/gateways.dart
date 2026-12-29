import 'dart:typed_data';

enum GalleryFailure { denied, full, other }

class GalleryException implements Exception {
  const GalleryException(this.failure);

  final GalleryFailure failure;

  @override
  String toString() => 'GalleryException(${failure.name})';
}

abstract interface class GallerySink {
  /// Throws a [GalleryException].
  Future<void> saveJpeg(Uint8List jpeg, String name);
}

class PickedFile {
  const PickedFile({
    required this.name,
    required this.size,
    required this.read,
  });

  final String name;
  final int size;
  final Future<Uint8List> Function() read;
}

abstract interface class FilePickerGateway {
  /// Null when the user cancels.
  Future<PickedFile?> pickSound();
}

abstract interface class ShareGateway {
  /// False when the system cannot share.
  Future<bool> shareText(String text, {required String subject});
}

abstract interface class UrlOpener {
  /// Opens the external browser. False when that fails.
  Future<bool> open(Uri url);
}

abstract interface class Haptics {
  /// Finger touches a control.
  void light();

  /// Stop.
  void medium();

  /// Driving got locked.
  void warning();
}

abstract interface class WakeLock {
  Future<void> enable();

  Future<void> disable();
}

abstract interface class ScreenMode {
  /// Hides or shows the system bars.
  Future<void> immersive({required bool enabled});
}
