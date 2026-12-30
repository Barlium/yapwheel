import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/control/link_state.dart';
import 'package:yapwheel/data/app_settings.dart';
import 'package:yapwheel/features/cockpit/cockpit_screen.dart';
import 'package:yapwheel/ui/app_page.dart';
import 'package:yapwheel/ui/look.dart';

import '../support/app_rig.dart';

const manual = AppSettings(autoConnect: false, language: LanguageChoice.de);

void main() {
  AppLook lookOnScreen(WidgetTester tester, Type screen) =>
      AppLook.of(tester.element(find.byType(screen).last));

  testWidgets('N-15 the first start shows the comic look', (tester) async {
    final rig = AppRig(tester, settings: manual);
    await rig.showApp(settle: true);
    expect(lookOnScreen(tester, AppPage), AppLook.comic);
    expect(rig.store.values, isNot(contains('look')));
    await rig.close();
  });

  testWidgets('N-15 the look changes at once and is saved', (tester) async {
    final rig = AppRig(
      tester,
      settings: manual.copyWith(look: LookChoice.clear),
    );
    await rig.showApp(settle: true);
    await tester.tap(find.bySemanticsLabel('Einstellungen'));
    await tester.pumpAndSettle();
    expect(lookOnScreen(tester, AppPage), AppLook.clear);
    expect(find.text('Adresse des Roboters'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Comic'));
    await tester.pump();
    expect(lookOnScreen(tester, AppPage), AppLook.comic);
    expect(find.text('ADRESSE DES ROBOTERS'), findsOneWidget);
    expect(rig.store.values['look'], 'comic');

    await tester.tap(find.bySemanticsLabel('Klar'));
    await tester.pump();
    expect(lookOnScreen(tester, AppPage), AppLook.clear);
    expect(rig.store.values['look'], 'clear');
    await rig.close();
  });

  testWidgets('N-15 screen readers hear which look is chosen', (tester) async {
    final rig = AppRig(
      tester,
      settings: manual.copyWith(look: LookChoice.comic),
    );
    await rig.showApp(settle: true);
    // Shown in capitals, read as a normal text.
    expect(find.text('VERBINDEN'), findsOneWidget);
    expect(find.bySemanticsLabel('Verbinden'), findsOneWidget);
    expect(find.bySemanticsLabel('VERBINDEN'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Einstellungen'));
    await tester.pumpAndSettle();
    for (final (name, isChosen) in [('Klar', false), ('Comic', true)]) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(name)),
        isSemantics(label: name, isButton: true, isSelected: isChosen),
      );
    }
    await rig.close();
  });

  for (final mode in ControlMode.values) {
    testWidgets('N-15 ${mode.name}: a new look while driving changes nothing '
        'else', (tester) async {
      final rig = AppRig(tester, settings: manual.copyWith(chosenMode: mode));
      await rig.connect();
      await rig.show(
        CockpitScreen(
          session: rig.session,
          onOpenDriveSettings: () async {},
          onOpenSounds: () async {},
        ),
      );
      final finger = await rig.press(mode);
      final before = rig.axes;
      expect(before, isNot((0, 0)));
      for (final look in [LookChoice.comic, LookChoice.clear]) {
        final commands = rig.robot.lastCommand;
        await rig.settings.update(rig.settings.value.copyWith(look: look));
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 50));
          expect(rig.axes, before);
          expect(rig.phase, LinkPhase.ready);
        }
        expect(rig.robot.lastCommand, isNot(same(commands)));
      }
      await finger.up();
      await tester.pump(const Duration(milliseconds: 60));
      expect(rig.axes, (0, 0));
      await rig.close();
    });
  }
}
