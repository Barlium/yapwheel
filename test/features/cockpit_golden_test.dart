@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/data/app_settings.dart';
import 'package:yapwheel/features/cockpit/cockpit_screen.dart';

import '../support/app_rig.dart';
import '../support/scenes.dart';

const _notchLandscape = EdgeInsets.fromLTRB(44, 0, 44, 0);
const _notchPortrait = EdgeInsets.fromLTRB(0, 48, 0, 20);

void main() {
  void golden(
    String name,
    Size size, {
    EdgeInsets padding = EdgeInsets.zero,
    AppSettings settings = const AppSettings(),
    Future<void> Function(AppRig rig)? arrange,
  }) {
    for (final look in LookChoice.values) {
      testWidgets('$name ${look.name}', (tester) async {
        final rig = AppRig(
          tester,
          settings: settings.copyWith(look: look),
          frames: practiceFrames(),
        );
        rig.setScreen(size);
        await rig.connect();
        await rig.showPicture();
        await rig.show(
          CockpitScreen(
            session: rig.session,
            onOpenDriveSettings: () async {},
            onOpenSounds: () async {},
          ),
          size: size,
          padding: padding,
        );
        await arrange?.call(rig);
        await tester.pump();
        await expectLater(
          find.byType(CockpitScreen),
          matchesGoldenFile(goldenFile(name, look)),
        );
        await rig.close();
      });
    }
  }

  const landscape = Size(844, 390), portrait = Size(390, 844);
  for (final mode in ControlMode.values) {
    golden(
      'cockpit_${mode.name}',
      landscape,
      padding: _notchLandscape,
      settings: AppSettings(chosenMode: mode),
    );
  }
  for (final mode in ControlMode.values) {
    golden(
      'cockpit_portrait_${mode.name}',
      portrait,
      padding: _notchPortrait,
      settings: AppSettings(chosenMode: mode),
    );
  }
  golden('cockpit_small', const Size(568, 320));
  golden('cockpit_tablet', const Size(1180, 820));

  golden(
    'cockpit_talking',
    landscape,
    padding: _notchLandscape,
    arrange: (rig) async {
      await rig.session.audio.talkDown();
      await rig.tester.pump(const Duration(milliseconds: 100));
    },
  );
  golden(
    'cockpit_left_handed',
    landscape,
    padding: _notchLandscape,
    settings: const AppSettings(leftHanded: true),
  );

  Future<void> freeze(AppRig rig) async {
    rig.robot.cameraFrozen = true;
    await rig.tester.pump(const Duration(milliseconds: 3200));
  }

  Future<void> silence(AppRig rig) async {
    rig.robot.statusPaused = true;
    await rig.tester.pump(const Duration(milliseconds: 2100));
  }

  golden(
    'cockpit_frozen',
    landscape,
    padding: _notchLandscape,
    arrange: freeze,
  );
  golden('cockpit_lost', landscape, padding: _notchLandscape, arrange: silence);
  golden(
    'cockpit_lost_portrait',
    portrait,
    padding: _notchPortrait,
    arrange: silence,
  );
  golden('cockpit_lost_small', const Size(568, 320), arrange: silence);
}
