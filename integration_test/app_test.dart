import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:yapwheel/app.dart';
import 'package:yapwheel/composition.dart';
import 'package:yapwheel/core/audio/pcm.dart';
import 'package:yapwheel/core/control/link_state.dart';
import 'package:yapwheel/core/sim/robot_model.dart';
import 'package:yapwheel/core/sim/robot_simulator.dart';
import 'package:yapwheel/data/app_settings.dart';
import 'package:yapwheel/features/cockpit/arrow_pad.dart';
import 'package:yapwheel/features/cockpit/cockpit_screen.dart';
import 'package:yapwheel/features/cockpit/joystick_pad.dart';
import 'package:yapwheel/features/cockpit/stop_button.dart';
import 'package:yapwheel/features/cockpit/talk_button.dart';
import 'package:yapwheel/features/cockpit/tilt_pad.dart';
import 'package:yapwheel/features/connect/start_screen.dart';
import 'package:yapwheel/features/sounds/sounds_screen.dart';
import 'package:yapwheel/platform/io/system_time.dart';
import 'package:yapwheel/session/diagnostics.dart';
import 'package:yapwheel/session/robot_session.dart';

/// The comic look shows some texts in capitals only.
Finder findText(String text) => find.byWidgetPredicate(
  (widget) => widget is Text && (widget.semanticsLabel ?? widget.data) == text,
);

/// The whole app on a device or emulator with all its plugins. The robot is
/// the simulator in the same process. The microphone has to be allowed before,
/// see docs/TESTING.md.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const settings = AppSettings(autoConnect: false, language: LanguageChoice.de);

  RobotSession? current;

  Future<void> until(
    WidgetTester tester,
    String what,
    bool Function() condition, {
    Duration limit = const Duration(seconds: 15),
  }) async {
    final watch = Stopwatch()..start();
    while (!condition()) {
      if (watch.elapsed > limit) {
        final report = Diagnostics.of(current!)
            .report(version: 'test', platform: 'test');
        fail('Waited too long for: $what\n$report');
      }
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> wait(WidgetTester tester, int milliseconds) async {
    final watch = Stopwatch()..start();
    while (watch.elapsedMilliseconds < milliseconds) {
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  Finder label(String text) => find.bySemanticsLabel(text);
  bool shown(Finder finder) => finder.evaluate().isNotEmpty;

  Future<List<Uint8List>> frames() async => [
    for (var i = 0; i < 32; i++)
      Uint8List.sublistView(
        await rootBundle.load(
          'assets/practice/room_${'$i'.padLeft(2, '0')}.jpg',
        ),
      ),
  ];

  testWidgets('drive, talk, play, take a photo, lose the signal', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
    ]);
    final model = RobotModel(SystemClock(), frames: await frames());
    final robot = RobotSimulator(model, const SystemScheduler());
    await robot.start();
    final services = AppServices.device(
      endpointOf: (host) => RobotEndpoint(
        host: '127.0.0.1',
        controlPort: robot.controlPort,
        cameraPort: robot.cameraPort,
        audioPort: robot.audioPort,
        localAudioPort: 0,
      ),
    );
    final session = current = services.session;
    await services.settings.load();
    await services.settings.update(settings);
    await session.sounds.load();
    for (final old in [...session.sounds.sounds]) {
      await session.sounds.delete(old);
    }
    await session.sounds.repository.add(
      'Testton',
      encodePcm16([
        for (var i = 0; i < 33075; i++) i % 40 < 20 ? 3000.0 : -3000.0,
      ]),
    );

    await tester.pumpWidget(YapwheelApp(services: services));
    await until(tester, 'start screen', () => shown(find.byType(StartScreen)));
    await tester.tap(findText('Verbinden'));
    await until(tester, 'cockpit', () => shown(find.byType(CockpitScreen)));
    await until(tester, 'picture', () => session.camera.image.value != null);
    // The screen turns and the bars disappear.
    await wait(tester, 1500);

    Future<void> driveAndStop(Finder start, Offset move) async {
      final finger = await tester.startGesture(tester.getCenter(start));
      await tester.pump();
      if (move != Offset.zero) await finger.moveBy(move);
      await until(tester, 'driving', () => model.lastCommand!.throttle == 6);
      await tester.tap(find.byType(StopButton));
      await until(tester, 'standing', () => model.lastCommand!.isNeutral);
      await finger.up();
      await tester.pump();
    }

    await driveAndStop(find.byType(JoystickPad), const Offset(0, -150));
    await tester.tap(label('Pfeile'));
    await until(tester, 'arrows', () => shown(find.byType(ArrowPad)));
    await driveAndStop(label('Vorwärts'), Offset.zero);

    // The device lies still, so tilting only has to stay neutral.
    await tester.tap(label('Neigung'));
    await until(tester, 'tilt', () => shown(find.byType(TiltPad)));
    final tilt = await tester.startGesture(
      tester.getCenter(find.byType(TiltPad)),
    );
    await wait(tester, 500);
    expect(model.lastCommand!.isNeutral, isTrue);
    await tilt.up();

    final beforeTalking = model.audioPackets.length;
    final talk = await tester.startGesture(
      tester.getCenter(find.byType(TalkButton)),
    );
    await until(
      tester,
      'voice',
      () => model.audioPackets.length > beforeTalking + 10,
    );
    await talk.up();
    await until(tester, 'silence', () => !session.audio.isTalking);

    await tester.tap(label('Foto speichern'));
    await until(tester, 'photo', () => shown(findText('Foto gespeichert')));

    await tester.tap(label('Sounds'));
    await until(tester, 'sounds', () => shown(find.byType(SoundsScreen)));
    await wait(tester, 400);
    final beforeSound = model.audioPackets.length;
    await tester.tap(label('Testton abspielen'));
    await until(
      tester,
      'sound',
      () => model.audioPackets.length > beforeSound + 10,
    );
    await tester.tap(label('Testton anhalten'));
    await tester.tap(label('Zurück'));
    await wait(tester, 500);

    model.statusPaused = true;
    await until(
      tester,
      'lost signal',
      () => shown(findText('Roboter meldet sich nicht')),
    );
    expect(session.link.phase, LinkPhase.locked);
    model.statusPaused = false;
    await until(tester, 'signal', () => session.link.phase == LinkPhase.ready);

    await tester.tap(label('Verbindung trennen'));
    await until(tester, 'start screen', () => shown(find.byType(StartScreen)));
    expect(model.lastCommand!.isNeutral, isTrue);
    expect(model.errors, isEmpty);

    await SystemChrome.setPreferredOrientations([]);
    await tester.pumpWidget(const SizedBox());
    await robot.close();
    semantics.dispose();
  });

  testWidgets('N-09 practice mode', (tester) async {
    final semantics = tester.ensureSemantics();
    final services = AppServices.device();
    await services.settings.update(settings);
    final session = current = services.session;
    await tester.pumpWidget(YapwheelApp(services: services));
    await until(tester, 'start screen', () => shown(find.byType(StartScreen)));
    await tester.tap(findText('Ohne Roboter ausprobieren'));
    await until(tester, 'cockpit', () => shown(find.byType(CockpitScreen)));
    await until(tester, 'picture', () => session.camera.image.value != null);
    await wait(tester, 800);

    final before = session.camera.image.value;
    final finger = await tester.startGesture(
      tester.getCenter(find.byType(JoystickPad)),
    );
    await finger.moveBy(const Offset(150, 0));
    await wait(tester, 1500);
    expect(session.camera.image.value, isNot(same(before)));
    await finger.up();
    await tester.tap(label('Verbindung trennen'));
    await until(tester, 'start screen', () => shown(find.byType(StartScreen)));
    await tester.pumpWidget(const SizedBox());
    semantics.dispose();
  });
}
