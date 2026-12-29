enum PermissionResult {
  granted,

  /// Not granted yet, asking is possible.
  denied,

  /// The system no longer asks. Only its settings help.
  blocked,
}

abstract interface class PermissionGate {
  Future<PermissionResult> microphone();

  Future<PermissionResult> requestMicrophone();

  Future<void> openAppSettings();
}
