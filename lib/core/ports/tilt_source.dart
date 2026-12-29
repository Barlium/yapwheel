/// Which way is up, in the coordinates of the device: x to the right edge, y to
/// the top edge, z out of the screen. Lying flat gives z, upright gives y.
class TiltReading {
  const TiltReading(this.x, this.y, this.z);

  final double x;
  final double y;
  final double z;
}

abstract interface class TiltSource {
  /// Fails when the device has no sensor.
  Stream<TiltReading> get readings;

  /// How far the picture is turned against the device, in quarter turns
  /// counted like Android's `Display.getRotation()`.
  Future<int> quarterTurns();
}
