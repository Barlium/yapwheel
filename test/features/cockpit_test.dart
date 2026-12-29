import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/control/link_state.dart';
import 'package:yapwheel/data/app_settings.dart';
import 'package:yapwheel/features/cockpit/arrow_pad.dart';
import 'package:yapwheel/features/cockpit/cockpit_screen.dart';
import 'package:yapwheel/features/cockpit/drive_pad.dart';
import 'package:yapwheel/features/cockpit/joystick_pad.dart';
import 'package:yapwheel/features/cockpit/speed_widgets.dart';
import 'package:yapwheel/features/cockpit/stop_button.dart';
import 'package:yapwheel/features/cockpit/talk_button.dart';
import 'package:yapwheel/features/cockpit/tilt_pad.dart';

import '../support/app_rig.dart';

const landscape = Size(844, 390);
const portrait = Size(390, 844);

void main() {
  RenderObject stopTarget() => find
      .descendant(of: find.byType(StopButton), matching: find.byType(Listener))
      .evaluate()
      .first
      .renderObject!;

  Future<AppRig> cockpit(
    WidgetTester tester, {
    AppSettings settings = const AppSettings(),
    Size size = landscape,
    bool screenReader = false,
    Future<void> Function()? onOpenDriveSettings,
  }) async {
    final rig = AppRig(tester, settings: settings);
    await rig.connect();
    await rig.show(
      CockpitScreen(
        session: rig.session,
        onOpenDriveSettings: onOpenDriveSettings ?? () async {},
        onOpenSounds: () async {},
      ),
      size: size,
      screenReader: screenReader,
    );
    return rig;
  }

  for (final (mode, look) in [
    for (final look in LookChoice.values)
      for (final mode in ControlMode.values) (mode, look),
  ]) {
    group(look == LookChoice.clear ? mode.name : '${mode.name}, comic', () {
      final settings = AppSettings(chosenMode: mode, look: look);

      testWidgets('drives, SAFE-5 release and cancel stop at once', (
        tester,
      ) async {
        final rig = await cockpit(tester, settings: settings);
        final finger = await rig.press(mode);
        expect(rig.axes, (6, 0));
        await finger.up();
        expect(rig.axes, (0, 0));
        final again = await rig.press(mode);
        expect(rig.axes, (6, 0));
        await again.cancel();
        expect(rig.axes, (0, 0));
        expect(rig.device.log, ['light', 'light']);
        await rig.close();
      });

      testWidgets('SAFE-5 rotating stops until pressed again', (tester) async {
        final rig = await cockpit(tester, settings: settings);
        final finger = await rig.press(mode);
        expect(rig.axes, (6, 0));
        rig.setScreen(portrait);
        await tester.pump();
        expect(rig.axes, (0, 0));
        await finger.moveBy(const Offset(0, -5));
        await tester.pump(const Duration(milliseconds: 200));
        expect(rig.axes, (0, 0));
        await finger.up();
        final again = await rig.press(mode);
        expect(rig.axes, (6, 0));
        await again.up();
        await rig.close();
      });

      testWidgets('SAFE-7 a second finger on Stop wins', (tester) async {
        final rig = await cockpit(tester, settings: settings);
        final finger = await rig.press(mode);
        final stop = await tester.startGesture(
          tester.getCenter(find.byType(StopButton)),
        );
        expect(rig.axes, (0, 0));
        await finger.moveBy(const Offset(0, -5));
        await tester.pump(const Duration(milliseconds: 300));
        expect(rig.axes, (0, 0));
        expect(rig.device.log, contains('medium'));
        await stop.up();
        await finger.up();
        await rig.close();
      });

      testWidgets('SAFE-2, SAFE-4 silence locks, Stop stays usable', (
        tester,
      ) async {
        final rig = await cockpit(tester, settings: settings);
        final finger = await rig.press(mode);
        rig.robot.statusPaused = true;
        await tester.pump(const Duration(milliseconds: 2100));
        await tester.pump();
        expect(rig.axes, (0, 0));
        expect(findText('Roboter meldet sich nicht'), findsOneWidget);
        expect(findText('Kein Signal'), findsOneWidget);
        expect(rig.device.log, contains('warning'));
        final before = rig.robot.commands.length;
        await tester.tapAt(tester.getCenter(find.byType(StopButton)));
        expect(rig.robot.commands.length, greaterThan(before));
        rig.robot.statusPaused = false;
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump();
        expect(findText('Roboter meldet sich nicht'), findsNothing);
        await finger.moveBy(const Offset(0, -5));
        await tester.pump(const Duration(milliseconds: 200));
        expect(rig.axes, (0, 0));
        await finger.up();
        await rig.close();
      });

      testWidgets('SAFE-5 leaving the cockpit stops', (tester) async {
        final rig = await cockpit(tester, settings: settings);
        final finger = await rig.press(mode);
        expect(rig.device.awake && rig.device.isImmersive, isTrue);
        await rig.show(const SizedBox());
        expect(rig.axes, (0, 0));
        expect(rig.device.awake || rig.device.isImmersive, isFalse);
        await finger.up();
        await rig.close();
      });
    });
  }

  testWidgets('SAFE-5 opening the drive settings stops first', (tester) async {
    var opened = 0;
    final rig = await cockpit(
      tester,
      onOpenDriveSettings: () async => opened++,
    );
    final finger = await rig.press(ControlMode.joystick);
    await tester.tap(find.bySemanticsLabel('Fahreinstellungen'));
    expect((opened, rig.axes), (1, (0, 0)));
    await finger.up();
    await rig.close();
  });

  testWidgets('SAFE-5 changing the mode stops and shows it', (tester) async {
    final rig = await cockpit(tester);
    final finger = await rig.press(ControlMode.joystick);
    await tester.tap(find.bySemanticsLabel('Pfeile'));
    expect(rig.axes, (0, 0));
    await tester.pump();
    expect(find.byType(ArrowPad), findsOneWidget);
    expect(rig.store.values['controlMode'], 'arrows');
    await finger.up();
    await tester.tap(find.bySemanticsLabel('Neigung'));
    await tester.pump();
    expect(find.byType(TiltPad), findsOneWidget);
    await rig.close();
  });

  testWidgets('N-01 a second finger on the joystick is ignored', (
    tester,
  ) async {
    final rig = await cockpit(tester);
    final finger = await rig.press(ControlMode.joystick);
    final center = tester.getCenter(find.byType(JoystickPad));
    final second = await tester.startGesture(center + const Offset(40, 40));
    await tester.pump(const Duration(milliseconds: 60));
    expect(rig.axes, (6, 0));
    await second.up();
    expect(rig.axes, (6, 0));
    await finger.up();
    await rig.close();
  });

  testWidgets('F-05 two arrows at once drive diagonally', (tester) async {
    final rig = await cockpit(
      tester,
      settings: const AppSettings(chosenMode: ControlMode.arrows),
    );
    final first = await tester.startGesture(
      tester.getCenter(find.bySemanticsLabel('Rückwärts')),
    );
    final second = await tester.startGesture(
      tester.getCenter(find.bySemanticsLabel('Rechts')),
    );
    await tester.pump(const Duration(milliseconds: 60));
    expect(rig.axes, (-6, 6));
    await first.up();
    await second.up();
    await rig.close();
  });

  testWidgets('N-02 a phone without sensor says so', (tester) async {
    final rig = await cockpit(
      tester,
      settings: const AppSettings(chosenMode: ControlMode.tilt),
    );
    rig.tilt.missing = true;
    final finger = await tester.startGesture(
      tester.getCenter(find.byType(TiltPad)),
    );
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('keinen Lagesensor'), findsOneWidget);
    expect(rig.session.input.isTilting, isFalse);
    await finger.up();
    await tester.pump(const Duration(seconds: 6));
    await rig.close();
  });

  testWidgets('N-02 the sensor only runs while held', (tester) async {
    final rig = await cockpit(
      tester,
      settings: const AppSettings(chosenMode: ControlMode.tilt),
    );
    expect(rig.tilt.isListening, isFalse);
    final finger = await rig.press(ControlMode.tilt);
    expect(rig.tilt.isListening, isTrue);
    await finger.up();
    expect(rig.tilt.isListening, isFalse);
    await rig.close();
  });

  group('keyboard', () {
    testWidgets('F-06 WASD and arrow keys drive, F-08 repeats are ignored', (
      tester,
    ) async {
      final rig = await cockpit(tester);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyW);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump(const Duration(milliseconds: 60));
      expect(rig.axes, (6, 6));
      final gesture = rig.session.input.command.gesture;
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyW);
      expect(rig.session.input.command.gesture, gesture);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyW);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump(const Duration(milliseconds: 60));
      expect(rig.axes, (6, 0), reason: 'arrow up is still down');
      await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowUp);
      expect(rig.axes, (0, 0));
      await rig.close();
    });

    testWidgets('F-07 space stops although a key is held', (tester) async {
      final rig = await cockpit(tester);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyS);
      await tester.pump(const Duration(milliseconds: 60));
      expect(rig.axes, (-6, 0));
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(rig.axes, (0, 0));
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyS);
      await tester.pump(const Duration(milliseconds: 200));
      expect(rig.axes, (0, 0));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyS);
      await rig.close();
    });

    testWidgets('F-06 keys do nothing while typing', (tester) async {
      final rig = await cockpit(tester);
      final focus = FocusNode();
      await rig.show(
        Stack(
          children: [
            CockpitScreen(
              session: rig.session,
              onOpenDriveSettings: () async {},
              onOpenSounds: () async {},
            ),
            EditableText(
              controller: TextEditingController(),
              focusNode: focus,
              style: const TextStyle(),
              cursorColor: const Color(0xFF000000),
              backgroundCursorColor: const Color(0xFF000000),
            ),
          ],
        ),
      );
      focus.requestFocus();
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyW);
      await tester.pump(const Duration(milliseconds: 60));
      expect(rig.axes, (0, 0));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyW);
      await rig.close();
    });
  });

  testWidgets('F-09, N-07 the slider ends at the limit', (tester) async {
    final rig = await cockpit(
      tester,
      settings: const AppSettings(strengthLimit: 10),
    );
    final slider = find.bySemanticsLabel('Tempo');
    await tester.tapAt(
      tester.getCenter(slider) +
          Offset(tester.getSize(slider).width / 2 - 2, 0),
    );
    await tester.pump();
    expect(rig.settings.value.strength, 10);
    expect(rig.store.values['strength'], 10);
    final finger = await rig.press(ControlMode.joystick);
    expect(rig.axes, (10, 0));
    await finger.up();
    await rig.close();
  });

  testWidgets('F-16, F-17 shows battery and Wi-Fi, unknown as a dash', (
    tester,
  ) async {
    final rig = await cockpit(tester);
    expect(find.text('~60 %'), findsOneWidget);
    expect(find.text('5/6'), findsOneWidget);
    rig.robot
      ..battery = 255
      ..wifi = 9;
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('–'), findsNWidgets(2));
    expect(find.bySemanticsLabel('Akku unbekannt'), findsOneWidget);
    await rig.close();
  });

  testWidgets('N-08 left-handed swaps joystick and stop', (tester) async {
    for (final size in [landscape, portrait]) {
      final rig = await cockpit(
        tester,
        size: size,
        settings: const AppSettings(leftHanded: true),
      );
      expect(
        tester.getCenter(find.byType(JoystickPad)).dx,
        greaterThan(tester.getCenter(find.byType(StopButton)).dx),
      );
      await rig.close();
    }
  });

  testWidgets('N-08 without vibration the phone stays still', (tester) async {
    final rig = await cockpit(
      tester,
      settings: const AppSettings(haptics: false),
    );
    final finger = await rig.press(ControlMode.joystick);
    await tester.tapAt(tester.getCenter(find.byType(StopButton)));
    rig.robot.statusPaused = true;
    await tester.pump(const Duration(seconds: 3));
    expect(rig.device.log, isEmpty);
    await finger.up();
    await rig.close();
  });

  testWidgets('a screen reader starts with arrows, a choice wins', (
    tester,
  ) async {
    final rig = await cockpit(tester, screenReader: true);
    expect(find.byType(ArrowPad), findsOneWidget);
    await rig.settings.update(
      const AppSettings(chosenMode: ControlMode.joystick),
    );
    await tester.pump();
    expect(find.byType(JoystickPad), findsOneWidget);
    await rig.close();
  });

  testWidgets('F-12 no picture: says so, driving works', (tester) async {
    final rig = await cockpit(tester);
    await tester.pump(const Duration(milliseconds: 2300));
    expect(find.textContaining('Warte auf das Kamerabild'), findsOneWidget);
    final finger = await rig.press(ControlMode.joystick);
    expect(rig.axes, (6, 0));
    await finger.up();
    await rig.close();
  });

  testWidgets('a break keeps the cockpit and explains it', (tester) async {
    final rig = await cockpit(tester);
    rig.network.transport.drop();
    await tester.pump();
    await tester.pump();
    expect(find.text('Verbindung wird neu aufgebaut'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Verbindung trennen').last);
    await tester.pump();
    expect(rig.phase, LinkPhase.disconnected);
    await rig.close();
  });

  testWidgets('N-15 everything to touch is at the same place in both looks', (
    tester,
  ) async {
    for (final mode in ControlMode.values) {
      for (final size in [landscape, portrait, const Size(568, 320)]) {
        final rig = await cockpit(
          tester,
          settings: AppSettings(chosenMode: mode),
          size: size,
        );
        List<Rect> places() => [
          for (final type in [StopButton, TalkButton, DrivePad, SpeedControl])
            tester.getRect(find.byType(type)),
        ];
        final before = places();
        await rig.settings.update(
          rig.settings.value.copyWith(look: LookChoice.comic),
        );
        await tester.pump();
        final after = places();
        expect(after.take(3), before.take(3), reason: '$mode $size');
        // In portrait the frame around the speed takes some of its width.
        expect(after.last.center.dy, before.last.center.dy);
        expect(after.last.height, before.last.height);
        await rig.close();
      }
    }
  });

  for (final size in [
    landscape,
    portrait,
    const Size(568, 320),
    const Size(320, 568),
    const Size(1180, 820),
    const Size(820, 1180),
  ]) {
    for (final locale in ['de', 'en']) {
      testWidgets('fits ${size.width}x${size.height} at 200 % in $locale', (
        tester,
      ) async {
        for (final (mode, look) in [
          for (final look in LookChoice.values)
            for (final mode in ControlMode.values) (mode, look),
        ]) {
          final rig = AppRig(
            tester,
            settings: AppSettings(chosenMode: mode, look: look),
          );
          await rig.connect();
          final screen = CockpitScreen(
            session: rig.session,
            onOpenDriveSettings: () async {},
            onOpenSounds: () async {},
          );
          for (final scale in [1.0, 2.0]) {
            for (final lost in [false, true]) {
              rig.robot.statusPaused = lost;
              await tester.pump(Duration(milliseconds: lost ? 2500 : 400));
              await rig.show(
                screen,
                size: size,
                textScale: scale,
                locale: Locale(locale),
              );
              expect(tester.takeException(), isNull);
              final stop = tester.getRect(find.byType(StopButton));
              expect((Offset.zero & size).contains(stop.topLeft), isTrue);
              expect((Offset.zero & size).contains(stop.bottomRight), isTrue);
              // SAFE-7: nothing may cover any part of it.
              for (final point in [
                stop.center,
                stop.deflate(3).topLeft,
                stop.deflate(3).topRight,
                stop.deflate(3).bottomLeft,
                stop.deflate(3).bottomRight,
              ]) {
                expect(
                  tester
                      .hitTestOnBinding(point)
                      .path
                      .any((entry) => entry.target == stopTarget()),
                  isTrue,
                  reason: '$point is covered',
                );
              }
              expect(stop.shortestSide, greaterThanOrEqualTo(48));
            }
          }
          await rig.close();
        }
      });
    }
  }
}
