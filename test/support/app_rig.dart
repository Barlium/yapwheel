import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/camera/camera_link.dart';
import 'package:yapwheel/core/control/control_engine.dart';
import 'package:yapwheel/core/control/control_link.dart';
import 'package:yapwheel/core/control/link_state.dart';
import 'package:yapwheel/core/ports/time.dart';
import 'package:yapwheel/core/sim/robot_model.dart';
import 'package:yapwheel/data/app_settings.dart';
import 'package:yapwheel/data/settings_repository.dart';
import 'package:yapwheel/l10n/app_localizations.dart';
import 'package:yapwheel/platform/io/system_time.dart';
import 'package:yapwheel/session/robot_session.dart';
import 'package:yapwheel/session/session_ports.dart';
import 'package:yapwheel/ui/theme.dart';
import 'package:yapwheel/ui/tokens.dart';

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

/// A whole session against a robot in memory, for widget tests.
class AppRig {
  AppRig(
    this.tester, {
    AppSettings settings = const AppSettings(),
    List<Uint8List> frames = const [],
  }) {
    clock = WidgetClock(tester);
    robot = RobotModel(clock, frames: frames);
    network = FakeNetwork(clock, scheduler, model: robot);
    this.settings = SettingsRepository(store)..value = settings;
    session = RobotSession(ports, this.settings);
    addTearDown(() {
      expect(robot.errors, isEmpty);
    });
  }

  final WidgetTester tester;
  final scheduler = const SystemScheduler();
  final binder = FakeNetworkBinder();
  final tilt = FakeTiltSource();
  final device = FakeDevice();
  final store = FakeSettingsStore();
  late final WidgetClock clock;
  late final RobotModel robot;
  late final FakeNetwork network;
  late final SettingsRepository settings;
  late final RobotSession session;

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
      WidgetsApp(
        color: AppColors.ink,
        debugShowCheckedModeBanner: false,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        textStyle: AppText.body,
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
            child: child,
          ),
        ),
      ),
    );
    await tester.pump();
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
