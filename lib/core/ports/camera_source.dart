import 'dart:typed_data';

/// The raw HTTP stream of the camera.
abstract interface class CameraSource {
  /// Connects when listened to and disconnects when cancelled. Reports a status
  /// other than 200 and lost connections as stream errors.
  Stream<Uint8List> open(String host, int port);
}

typedef CameraSourceFactory = CameraSource Function();
