import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/telemetry/battery_estimate.dart';

import '../../support/bytes.dart';

void main() {
  test('F-16 ignores a spike and follows a lasting change', () {
    final estimate = BatteryEstimate();
    expect(estimate.display, isNull);
    expect([50, 50, 90, 50, 50].map(estimate.update), [50, 50, 50, 50, 50]);
    expect([for (var i = 0; i < 30; i++) estimate.update(80)].last, 80);
    expect(estimate.update(255), 80);
  });

  test('F-16 three invalid readings in a row become unknown', () {
    final estimate = BatteryEstimate();
    expect([55, 255, 255, 255, 70].map(estimate.update), [
      55,
      55,
      55,
      null,
      70,
    ]);
  });

  test('the display moves in steps of five within 0 to 100', () {
    expect(BatteryEstimate().update(12), 10);
    expect(BatteryEstimate().update(13), 15);
    expect(BatteryEstimate().update(0), 0);
    expect(BatteryEstimate().update(100), 100);
    expect(BatteryEstimate().update(-1), isNull);
  });

  test('50 runs match the Python original', () {
    final runs = loadFixture<Map<String, Object?>>('battery_runs');
    expect(runs, hasLength(50));
    for (final run in runs) {
      final estimate = BatteryEstimate();
      final raw = (run['raw']! as List<Object?>).cast<int>();
      expect(raw.map(estimate.update).toList(), run['shown']);
    }
  });
}
