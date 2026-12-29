import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:yapwheel/app.dart';
import 'package:yapwheel/composition.dart';
import 'package:yapwheel/data/app_settings.dart';
import 'package:yapwheel/features/cockpit/cockpit_screen.dart';
import 'package:yapwheel/features/cockpit/joystick_pad.dart';

/// Live picture and joystick for some seconds. Only a profile build gives
/// useful numbers, see docs/TESTING.md.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  for (final look in LookChoice.values) {
    testWidgets('camera and joystick stay smooth, ${look.name}', (
      tester,
    ) async {
      final services = AppServices.device();
      await services.settings.update(
        AppSettings(
          autoConnect: false,
          language: LanguageChoice.de,
          look: look,
        ),
      );
      await tester.pumpWidget(YapwheelApp(services: services));
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.bySemanticsLabel('Ohne Roboter ausprobieren'));
      final waited = Stopwatch()..start();
      while (find.byType(CockpitScreen).evaluate().isEmpty) {
        expect(waited.elapsed, lessThan(const Duration(seconds: 15)));
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pump(const Duration(seconds: 2));

      final timings = <FrameTiming>[];
      void collect(List<FrameTiming> more) => timings.addAll(more);
      var pictures = 0;
      void count() => pictures++;
      binding.addTimingsCallback(collect);
      services.session.camera.image.addListener(count);

      final watch = Stopwatch()..start();
      final center = tester.getCenter(find.byType(JoystickPad));
      final finger = await tester.startGesture(center);
      while (watch.elapsed < const Duration(seconds: 6)) {
        final step = watch.elapsedMilliseconds ~/ 16 % 60;
        await finger.moveTo(center + Offset(80, (step - 30).toDouble()));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await finger.up();
      // Timings arrive in groups.
      await tester.pump(const Duration(seconds: 1));
      binding.removeTimingsCallback(collect);
      services.session.camera.image.removeListener(count);

      double milliseconds(Duration Function(FrameTiming) part, double share) {
        final all = [for (final frame in timings) part(frame)]..sort();
        return all[((all.length - 1) * share).round()].inMicroseconds / 1000;
      }

      final report = {
        'frames': timings.length,
        'pictures_per_second': pictures / 7,
        'build_ms_median': milliseconds((f) => f.buildDuration, .5),
        'build_ms_p90': milliseconds((f) => f.buildDuration, .9),
        'raster_ms_median': milliseconds((f) => f.rasterDuration, .5),
        'raster_ms_p90': milliseconds((f) => f.rasterDuration, .9),
      };
      debugPrint('PERFORMANCE ${look.name} $report');
      (binding.reportData ??= {})[look.name] = report;
      expect(report['pictures_per_second'], greaterThan(15));

      await services.session.disconnect();
      await tester.pumpWidget(const SizedBox());
    });
  }
}
