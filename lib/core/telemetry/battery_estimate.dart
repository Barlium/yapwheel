import '../protocol/protocol_constants.dart';

/// Keeps short jumps of the battery reading away from the display.
class BatteryEstimate {
  static const _window = 9;
  static const _smoothing = 0.12;
  static const _invalidLimit = 3;
  static const _step = 5;

  final _samples = <int>[];
  double? _filtered;
  int _invalidCount = 0;

  /// Displayed percentage in steps of five, or null when unknown.
  int? get display {
    final filtered = _filtered;
    if (filtered == null) return null;
    return (_step * _roundHalfEven(filtered / _step)).clamp(
      0,
      StatusLayout.maxBattery,
    );
  }

  /// Adds a raw reading and returns [display].
  int? update(int raw) {
    if (raw < 0 || raw > StatusLayout.maxBattery) {
      if (++_invalidCount >= _invalidLimit) {
        _samples.clear();
        _filtered = null;
      }
      return display;
    }
    _invalidCount = 0;
    _samples.add(raw);
    if (_samples.length > _window) _samples.removeAt(0);
    final previous = _filtered;
    _filtered = previous == null
        ? _median()
        : previous + _smoothing * (_median() - previous);
    return display;
  }

  double _median() {
    final sorted = [..._samples]..sort();
    final middle = sorted.length ~/ 2;
    if (sorted.length.isOdd) return sorted[middle].toDouble();
    return (sorted[middle - 1] + sorted[middle]) / 2;
  }

  /// The original rounds halves to the even number, Dart rounds them away
  /// from zero.
  static int _roundHalfEven(double value) {
    final floor = value.floor();
    if (value - floor == 0.5) return floor.isEven ? floor : floor + 1;
    return value.round();
  }
}
