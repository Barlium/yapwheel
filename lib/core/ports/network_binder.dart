enum BindResult {
  bound,

  /// No Wi-Fi within the time limit.
  timeout,
  failed,
}

/// Keeps traffic on the robot's Wi-Fi although it has no internet.
abstract interface class NetworkBinder {
  Future<BindResult> bind(Duration timeout);

  /// Fires when the bound Wi-Fi disappears.
  Stream<void> get lost;

  Future<void> release();

  /// Opens the system's Wi-Fi settings. False where the system forbids it.
  Future<bool> openWifiSettings();
}
