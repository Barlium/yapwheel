/// Direction of gravity in the coordinates of the device: x to the right edge,
/// y to the top edge, z out of the screen, for the device held upright.
class TiltReading {
  const TiltReading(this.x, this.y, this.z);

  final double x;
  final double y;
  final double z;
}

abstract interface class TiltSource {
  /// Fails when the device has no sensor.
  Stream<TiltReading> get readings;
}
