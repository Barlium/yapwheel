import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/ports/gateways.dart';
import 'package:yapwheel/core/ports/mic_source.dart';
import 'package:yapwheel/core/ports/permission_gate.dart';
import 'package:yapwheel/data/app_settings.dart';
import 'package:yapwheel/features/cockpit/cockpit_screen.dart';
import 'package:yapwheel/features/cockpit/stop_button.dart';
import 'package:yapwheel/features/cockpit/talk_button.dart';

import '../support/app_rig.dart';
import '../support/scenes.dart';

const landscape = Size(844, 390);
const notice = 'Deine Stimme kommt aus dem Roboter. Loslassen beendet.';

void main() {
  Future<AppRig> cockpit(
    WidgetTester tester, {
    AppSettings settings = const AppSettings(),
    bool withPicture = false,
  }) async {
    final rig = AppRig(
      tester,
      settings: settings,
      frames: withPicture ? practiceFrames() : const [],
    );
    await rig.connect();
    if (withPicture) await rig.showPicture();
    await rig.show(
      CockpitScreen(
        session: rig.session,
        onOpenDriveSettings: () async {},
        onOpenSounds: () async {},
      ),
    );
    return rig;
  }

  Future<TestGesture> hold(WidgetTester tester) async {
    final finger = await tester.startGesture(
      tester.getCenter(find.byType(TalkButton)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    return finger;
  }

  for (final (mode, look) in [
    for (final look in LookChoice.values)
      for (final mode in ControlMode.values) (mode, look),
  ]) {
    final name = look == LookChoice.clear ? mode.name : '${mode.name}, comic';
    testWidgets('$name: driving and talking with two fingers', (tester) async {
      final rig = await cockpit(
        tester,
        settings: AppSettings(chosenMode: mode, look: look),
      );
      final drive = await rig.press(mode);
      final talk = await hold(tester);
      expect(rig.axes, (6, 0));
      expect(rig.robot.audioPackets.length, greaterThan(3));
      expect(find.text(notice), findsOneWidget);
      await drive.up();
      expect(rig.axes, (0, 0));
      expect(rig.session.audio.isTalking, isTrue);
      await talk.up();
      await tester.pump();
      expect(rig.session.audio.isTalking, isFalse);
      expect(find.text(notice), findsNothing);
      await rig.close();
    });

    testWidgets('$name: SAFE-7 Stop also ends talking', (tester) async {
      final rig = await cockpit(
        tester,
        settings: AppSettings(chosenMode: mode, look: look),
      );
      final drive = await rig.press(mode);
      final talk = await hold(tester);
      await tester.tapAt(tester.getCenter(find.byType(StopButton)));
      final count = rig.robot.audioPackets.length;
      expect((rig.axes, rig.session.audio.isTalking), ((0, 0), false));
      await tester.pump(const Duration(seconds: 1));
      expect(rig.robot.audioPackets.length, count);
      expect(rig.mic.isOpen, isFalse);
      await talk.up();
      await drive.up();
      await rig.close();
    });
  }

  testWidgets('SAFE-9 a silent robot ends talking', (tester) async {
    final rig = await cockpit(tester);
    final talk = await hold(tester);
    rig.robot.statusPaused = true;
    await tester.pump(const Duration(milliseconds: 2500));
    expect(rig.session.audio.isTalking, isFalse);
    expect(rig.mic.isOpen, isFalse);
    await talk.up();
    // The button is off now.
    final again = await hold(tester);
    expect(rig.session.audio.isTalking, isFalse);
    await again.up();
    await rig.close();
  });

  testWidgets('SAFE-6 leaving the foreground ends talking', (tester) async {
    final rig = await cockpit(tester);
    final talk = await hold(tester);
    rig.session.appStateChanged(resumed: false, hidden: false);
    expect(rig.session.audio.isTalking, isFalse);
    await talk.up();
    await rig.close();
  });

  testWidgets('rotating ends talking, because the button moves', (
    tester,
  ) async {
    final rig = await cockpit(tester);
    final talk = await hold(tester);
    rig.setScreen(const Size(390, 844));
    await tester.pump();
    expect(rig.session.audio.isTalking, isFalse);
    await tester.pump(const Duration(milliseconds: 100));
    expect(rig.mic.isOpen, isFalse);
    await talk.up();
    await rig.close();
  });

  testWidgets('F-14 a very short press leaves nothing running', (tester) async {
    final rig = await cockpit(tester);
    final center = tester.getCenter(find.byType(TalkButton));
    for (var i = 0; i < 4; i++) {
      final finger = await tester.startGesture(center);
      await finger.up();
    }
    await tester.pump(const Duration(milliseconds: 300));
    expect(rig.session.audio.isTalking, isFalse);
    expect(rig.mic.isOpen, isFalse);
    final finger = await hold(tester);
    expect(rig.session.audio.isTalking, isTrue);
    await finger.up();
    await rig.close();
  });

  testWidgets('F-07 holding T talks', (tester) async {
    final rig = await cockpit(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyT);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyT);
    expect(rig.session.audio.isTalking, isTrue);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyT);
    expect(rig.session.audio.isTalking, isFalse);
    await rig.close();
  });

  testWidgets('a screen reader starts and ends with a tap', (tester) async {
    final rig = await cockpit(tester);
    final node = find.semantics.byLabel('Sprechen');
    tester.semantics.tap(node);
    await tester.pump(const Duration(milliseconds: 300));
    expect(rig.session.audio.isTalking, isTrue);
    tester.semantics.tap(node);
    await tester.pump();
    expect(rig.session.audio.isTalking, isFalse);
    await rig.close();
  });

  group('microphone permission', () {
    testWidgets('explains, asks, then talks at the next press', (tester) async {
      final rig = await cockpit(tester);
      rig.gate.state = PermissionResult.denied;
      final drive = await rig.press(ControlMode.joystick);
      final talk = await hold(tester);
      expect(find.textContaining('braucht Yapwheel das Mikrofon'), findsOne);
      expect(rig.axes, (0, 0), reason: 'the question covers the controls');
      expect(rig.gate.log, isEmpty);
      await talk.up();
      await drive.up();
      await tester.tap(find.text('Weiter'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(rig.gate.log, ['request']);
      final again = await hold(tester);
      expect(rig.session.audio.isTalking, isTrue);
      await again.up();
      await rig.close();
    });

    testWidgets('refused: driving still works', (tester) async {
      final rig = await cockpit(tester);
      rig.gate
        ..state = PermissionResult.denied
        ..answer = PermissionResult.denied;
      final talk = await hold(tester);
      await talk.up();
      await tester.tap(find.text('Abbrechen'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(rig.gate.log, isEmpty);
      final drive = await rig.press(ControlMode.joystick);
      expect(rig.axes, (6, 0));
      await drive.up();
      await rig.close();
    });

    testWidgets('blocked: leads to the settings', (tester) async {
      final rig = await cockpit(tester);
      rig.gate
        ..state = PermissionResult.denied
        ..answer = PermissionResult.blocked;
      final talk = await hold(tester);
      await talk.up();
      await tester.tap(find.text('Weiter'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('Das Mikrofon ist gesperrt'), findsOneWidget);
      await tester.tap(find.text('Einstellungen des Handys öffnen'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(rig.gate.log, ['request', 'settings']);
      await rig.close();
    });

    testWidgets('a busy microphone is explained', (tester) async {
      final rig = await cockpit(tester);
      rig.mic.failure = MicFailure.busy;
      final talk = await hold(tester);
      expect(find.textContaining('gerade nicht verfügbar'), findsOneWidget);
      await talk.up();
      await tester.pump(const Duration(seconds: 6));
      expect(find.textContaining('gerade nicht verfügbar'), findsNothing);
      await rig.close();
    });
  });

  group('N-06 photo', () {
    // Only usable inside a test, when semantics are on.
    Finder button() => find.bySemanticsLabel('Foto speichern');

    testWidgets('saves the original JPEG', (tester) async {
      final rig = await cockpit(tester, withPicture: true);
      await tester.tap(button());
      await tester.pump();
      await tester.pump();
      expect(find.text('Foto gespeichert'), findsOneWidget);
      expect(practiceFrames(), contains(equals(rig.gateways.photos.single)));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Foto gespeichert'), findsNothing);
      await rig.close();
    });

    testWidgets('is off without a picture', (tester) async {
      final rig = await cockpit(tester);
      await tester.tap(button());
      await tester.pump();
      expect(rig.gateways.photos, isEmpty);
      expect(
        tester.getSemantics(button()),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
      await rig.close();
    });

    for (final (failure, text) in [
      (GalleryFailure.denied, 'darf keine Fotos speichern'),
      (GalleryFailure.full, 'Kein Speicherplatz für das Foto'),
      (GalleryFailure.other, 'wurde nicht gespeichert'),
    ]) {
      testWidgets('${failure.name} is explained', (tester) async {
        final rig = await cockpit(tester, withPicture: true);
        rig.gateways.galleryFailure = failure;
        await tester.tap(button());
        await tester.pump();
        await tester.pump();
        expect(find.textContaining(text), findsOneWidget);
        await tester.pump(const Duration(seconds: 6));
        await rig.close();
      });
    }
  });
}
