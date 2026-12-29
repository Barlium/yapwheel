@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/ports/control_transport.dart';
import 'package:yapwheel/features/connect/connecting_screen.dart';
import 'package:yapwheel/features/connect/failure_screen.dart';
import 'package:yapwheel/features/connect/start_screen.dart';

import '../support/app_rig.dart';

void main() {
  const landscape = Size(844, 390), portrait = Size(390, 844);

  Future<AppRig> arrange(WidgetTester tester, String name) async {
    final rig = AppRig(tester);
    if (name == 'connecting') {
      rig.robot.statusPaused = true;
      await rig.session.connect();
      await tester.pump(const Duration(milliseconds: 100));
    } else if (name == 'failure') {
      rig.network.connectFailure = LinkFailureKind.unreachable;
      await rig.session.connect();
      await tester.pump(const Duration(milliseconds: 100));
    }
    return rig;
  }

  Widget screen(AppRig rig, String name) => switch (name) {
    'start' => StartScreen(
      session: rig.session,
      onOpenSettings: () {},
      onPractice: () {},
    ),
    'connecting' => ConnectingScreen(session: rig.session),
    _ => FailureScreen(session: rig.session, onOpenDiagnostics: () {}),
  };

  for (final name in ['start', 'connecting', 'failure']) {
    for (final size in [portrait, landscape]) {
      final direction = size == portrait ? 'portrait' : 'landscape';
      testWidgets('$name $direction', (tester) async {
        final rig = await arrange(tester, name);
        await rig.show(
          screen(rig, name),
          size: size,
          padding: size == portrait
              ? const EdgeInsets.fromLTRB(0, 48, 0, 20)
              : const EdgeInsets.symmetric(horizontal: 44),
        );
        await expectLater(
          find.byWidgetPredicate((widget) => widget.key == appRigScreen),
          matchesGoldenFile('goldens/${name}_$direction.png'),
        );
        await rig.close();
      });
    }

    testWidgets('$name fits everywhere at 200 %', (tester) async {
      final rig = await arrange(tester, name);
      for (final locale in ['de', 'en']) {
        for (final size in const [
          portrait,
          landscape,
          Size(320, 568),
          Size(568, 320),
          Size(820, 1180),
        ]) {
          await rig.show(
            screen(rig, name),
            size: size,
            textScale: 2,
            locale: Locale(locale),
          );
          expect(tester.takeException(), isNull, reason: '$locale $size');
        }
      }
      await rig.close();
    });
  }
}
