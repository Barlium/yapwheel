@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/ports/control_transport.dart';
import 'package:yapwheel/data/app_settings.dart';
import 'package:yapwheel/features/connect/connecting_screen.dart';
import 'package:yapwheel/features/connect/failure_screen.dart';
import 'package:yapwheel/features/connect/start_screen.dart';

import '../support/app_rig.dart';

void main() {
  const landscape = Size(844, 390), portrait = Size(390, 844);

  Future<AppRig> arrange(
    WidgetTester tester,
    String name, [
    LookChoice look = LookChoice.clear,
  ]) async {
    final rig = AppRig(tester, settings: AppSettings(look: look));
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
      for (final look in LookChoice.values) {
        testWidgets('$name $direction ${look.name}', (tester) async {
          final rig = await arrange(tester, name, look);
          await rig.show(
            screen(rig, name),
            size: size,
            padding: size == portrait
                ? const EdgeInsets.fromLTRB(0, 48, 0, 20)
                : const EdgeInsets.symmetric(horizontal: 44),
          );
          await expectLater(
            find.byWidgetPredicate((widget) => widget.key == appRigScreen),
            matchesGoldenFile(goldenFile('${name}_$direction', look)),
          );
          await rig.close();
        });
      }
    }

    for (final look in LookChoice.values) {
      testWidgets('$name fits everywhere at 200 %, ${look.name}', (
        tester,
      ) async {
        final rig = await arrange(tester, name, look);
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
            if (hasRoomForWords(size)) {
              expect(brokenWords(tester), isEmpty, reason: '$locale $size');
            }
            expect(tester.takeException(), isNull, reason: '$locale $size');
          }
        }
        await rig.close();
      });
    }
  }
}
