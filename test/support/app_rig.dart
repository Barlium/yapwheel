import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/app.dart';
import 'package:yapwheel/composition.dart';
import 'package:yapwheel/core/audio/pcm.dart';
import 'package:yapwheel/core/audio/wav.dart';
import 'package:yapwheel/core/camera/camera_link.dart';
import 'package:yapwheel/core/control/control_engine.dart';
import 'package:yapwheel/core/control/control_link.dart';
import 'package:yapwheel/core/control/link_state.dart';
import 'package:yapwheel/core/ports/tilt_source.dart';
import 'package:yapwheel/core/ports/time.dart';
import 'package:yapwheel/core/sim/robot_model.dart';
import 'package:yapwheel/data/app_settings.dart';
import 'package:yapwheel/data/settings_repository.dart';
import 'package:yapwheel/features/cockpit/joystick_pad.dart';
import 'package:yapwheel/features/cockpit/tilt_pad.dart';
import 'package:yapwheel/l10n/app_localizations.dart';
import 'package:yapwheel/platform/io/system_time.dart';
import 'package:yapwheel/session/robot_session.dart';
import 'package:yapwheel/session/session_ports.dart';
import 'package:yapwheel/ui/app_text.dart';
import 'package:yapwheel/ui/look.dart';

import 'fake_mic.dart';
import 'fake_platform.dart';
import 'fake_transport.dart';

/// The fake time of a widget test. Moves with `tester.pump(duration)`.
class WidgetClock implements MonotonicClock {
  WidgetClock(WidgetTester tester)
    : _binding = tester.binding,
      _start = tester.binding.clock.now();

  final TestWidgetsFlutterBinding _binding;
  final DateTime _start;

  @override
  Duration get elapsed => _binding.clock.now().difference(_start);
}

/// Finds the shown screen for golden images.
const appRigScreen = ValueKey('screen');

/// Golden images of the comic look have their own names.
String goldenFile(String name, LookChoice look) =>
    'goldens/${look == LookChoice.clear ? '' : '${look.name}_'}$name.png';

/// Finds a text in every look, also when it is shown in capitals.
Finder findText(String text) => find.byWidgetPredicate(
  (widget) => widget is Text && (widget.semanticsLabel ?? widget.data) == text,
  description: 'text "$text"',
);

/// Smaller screens have no room for the longest words at 200 %.
bool hasRoomForWords(Size size) => size.shortestSide >= 390;

/// Like [findText], but [part] is enough.
Finder findTextContaining(String part) => find.byWidgetPredicate(
  (widget) =>
      widget is Text &&
      (widget.semanticsLabel ?? widget.data ?? '').contains(part),
  description: 'text with "$part"',
);

/// All shown words that are broken in the middle because they are too wide.
List<String> brokenWords(WidgetTester tester) => [
  for (final element in find.byType(RichText).evaluate())
    if (element.renderObject case final RenderParagraph text)
      for (final word in RegExp(
        r'[^\s\-/]+',
      ).allMatches(text.text.toPlainText()))
        if (text
                .getBoxesForSelection(
                  TextSelection(baseOffset: word.start, extentOffset: word.end),
                )
                .map((box) => box.top.round())
                .toSet()
                .length >
            1)
          word[0]!,
];

/// The four sounds of the design.
Future<void> fillSounds(AppRig rig) async {
  for (final (name, seconds) in [
    ('Hallo zusammen', 2.0),
    ('Platz da!', 1.4),
    ('Fanfare', 3.2),
    ('Gute Nacht', 2.1),
  ]) {
    final samples = List.filled((seconds * 11025).round(), 9000.0);
    await rig.session.sounds.repository.add(name, encodePcm16(samples));
  }
}

/// A whole session against a robot in memory, for widget tests.
class AppRig {
  AppRig(
    this.tester, {
    AppSettings settings = const AppSettings(),
    List<Uint8List> frames = const [],
    this.asksForLocalNetwork = false,
    this.connectRetryWindow = Duration.zero,
    Uri? repository,
  }) {
    clock = WidgetClock(tester);
    robot = RobotModel(clock, frames: frames);
    network = FakeNetwork(clock, scheduler, model: robot);
    this.settings = SettingsRepository(store)..value = settings;
    services = AppServices(
      settings: this.settings,
      urls: gateways,
      share: gateways,
      repository: repository,
      ports: ports,
    );
    addTearDown(() {
      expect(robot.errors, isEmpty);
    });
  }

  final WidgetTester tester;
  final bool asksForLocalNetwork;
  final Duration connectRetryWindow;
  final scheduler = const SystemScheduler();
  final binder = FakeNetworkBinder();
  final tilt = FakeTiltSource();
  final device = FakeDevice();
  final store = FakeSettingsStore();
  final gate = FakePermissionGate();
  final gateways = FakeGateways();
  final practice = FakePracticeRobot();
  final soundStore = FakeSoundStore();
  final decoder = FakeAudioDecoder();
  late final mic = FakeMic(scheduler);
  late final WidgetClock clock;
  late final RobotModel robot;
  late final FakeNetwork network;
  late final SettingsRepository settings;
  late final AppServices services;

  RobotSession get session => services.session;

  late final ports = SessionPorts(
    clock: clock,
    scheduler: scheduler,
    control: DirectControlLink(
      (emit) => ControlEngine(
        createTransport: network.createTransport,
        clock: clock,
        scheduler: scheduler,
        emit: emit,
      ),
    ),
    camera: DirectCameraLink(network.createCamera, scheduler),
    binder: binder,
    tilt: tilt,
    haptics: device,
    wakeLock: device,
    screenMode: device,
    createDatagrams: network.createDatagrams,
    microphone: mic,
    permissions: gate,
    gallery: gateways,
    files: gateways,
    decoder: decoder,
    soundStore: soundStore,
    practice: practice,
    convertWav: (file, run) async => importWav(file),
    asksForLocalNetwork: asksForLocalNetwork,
    connectRetryWindow: connectRetryWindow,
  );

  LinkPhase get phase => session.link.phase;
  (int, int) get axes =>
      (robot.lastCommand!.throttle, robot.lastCommand!.steering);

  /// Sets the screen in logical pixels and shows [child].
  Future<void> show(
    Widget child, {
    Size size = const Size(844, 390),
    EdgeInsets padding = EdgeInsets.zero,
    double textScale = 1,
    Locale locale = const Locale('de'),
    bool screenReader = false,
  }) async {
    setScreen(size);
    await tester.pumpWidget(
      ValueListenableBuilder(
        valueListenable: settings,
        builder: (context, values, child) =>
            LookScope(look: lookOf(values.look), child: child!),
        child: Builder(
          builder: (context) =>
              _app(context, child, padding, textScale, locale, screenReader),
        ),
      ),
    );
    await tester.pump();
  }

  Widget _app(
    BuildContext context,
    Widget child,
    EdgeInsets padding,
    double textScale,
    Locale locale,
    bool screenReader,
  ) => WidgetsApp(
    color: AppLook.of(context).colors.ink,
    debugShowCheckedModeBanner: false,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    textStyle: AppText.styleOf(context, TextRole.body),
    pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
        PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          padding: padding,
          viewPadding: padding,
          textScaler: TextScaler.linear(textScale),
          accessibleNavigation: screenReader,
          disableAnimations: true,
        ),
        child: KeyedSubtree(key: appRigScreen, child: child),
      ),
    ),
  );

  /// Starts the whole app, like on the phone.
  Future<void> showApp({
    Size size = const Size(390, 844),
    bool settle = false,
  }) async {
    setScreen(size);
    await tester.pumpWidget(YapwheelApp(services: services));
    settle ? await tester.pumpAndSettle() : await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));
  }

  void setScreen(Size size) {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(tester.view.reset);
  }

  /// Connected and ready to drive.
  Future<void> connect() async {
    await session.connect();
    await tester.pump(const Duration(milliseconds: 50));
    expect(phase, LinkPhase.ready);
  }

  /// Full speed ahead with a real finger.
  Future<TestGesture> press(ControlMode mode) async {
    final TestGesture finger;
    switch (mode) {
      case ControlMode.joystick:
        finger = await tester.startGesture(
          tester.getCenter(find.byType(JoystickPad)),
        );
        await finger.moveBy(const Offset(0, -100));
      case ControlMode.arrows:
        finger = await tester.startGesture(
          tester.getCenter(find.bySemanticsLabel('Vorwärts')),
        );
      case ControlMode.tilt:
        finger = await tester.startGesture(
          tester.getCenter(find.byType(TiltPad)),
        );
        await tester.pump();
        tilt.tilt(const TiltReading(0, 9.8, 0));
        for (var i = 0; i < 30; i++) {
          tilt.tilt(const TiltReading(0, 6, 7.7));
        }
    }
    await tester.pump(const Duration(milliseconds: 60));
    return finger;
  }

  /// Decodes one camera picture for real, which fake time cannot do.
  Future<void> showPicture() async {
    ui.Image? image() => session.camera.image.value;
    for (var i = 0; i < 40 && image() == null; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
    await tester.pump();
    expect(image(), isNotNull);
  }

  /// Ends all timers. Every widget test has to finish with this.
  Future<void> close() async {
    await tester.pumpWidget(const SizedBox());
    session.dispose();
    await tester.pump(const Duration(seconds: 1));
  }
}
