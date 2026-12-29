import 'dart:ui' show PictureRecorder;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/ui/app_text.dart';
import 'package:yapwheel/ui/ink/ink_decoration.dart';
import 'package:yapwheel/ui/ink/ink_paths.dart';
import 'package:yapwheel/ui/look.dart';
import 'package:yapwheel/ui/surface.dart';
import 'package:yapwheel/ui/tappable.dart';

void main() {
  test('drawings are the same every time', () {
    expect(tornLine(300, seed: 3, depth: 4), tornLine(300, seed: 3, depth: 4));
    expect(
      tornLine(300, seed: 3, depth: 4),
      isNot(tornLine(300, seed: 4, depth: 4)),
    );
    final line = tornLine(300, seed: 3, depth: 4);
    expect(line.last, const Offset(300, 0));
    expect(line.every((point) => point.dy.abs() <= 4), isTrue);
  });

  test('a star stays within its size', () {
    final bounds = burst(spikes: 18, outer: 50, inner: 44, seed: 4).getBounds();
    expect(bounds.longestSide, lessThanOrEqualTo(100));
    expect(bounds.shortestSide, greaterThan(88));
  });

  test('the shadow of an ink shape takes no touches', () {
    const shape = InkDecoration(
      color: Color(0xFFFFFFFF),
      ink: Color(0xFF000000),
      shadow: 6,
    );
    const size = Size(100, 50);
    expect(shape.hitTest(size, const Offset(50, 25)), isTrue);
    expect(shape.hitTest(size, const Offset(50, 52)), isFalse);
    expect(shape.hitTest(size, const Offset(103, 25)), isFalse);
  });

  test('every role has a style in every look, light letters an edge', () {
    for (final look in [AppLook.clear, AppLook.comic]) {
      for (final role in TextRole.values) {
        expect(look.text(role).style.color, isNotNull, reason: role.name);
        expect(
          look.text(role).style.fontSize,
          greaterThanOrEqualTo(13),
          reason: role.name,
        );
      }
    }
  });

  Future<void> show(
    WidgetTester tester,
    Widget child, {
    AppLook look = AppLook.comic,
    bool reducedMotion = false,
    double textScale = 1,
  }) => tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: const Size(800, 600),
        disableAnimations: reducedMotion,
        textScaler: TextScaler.linear(textScale),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: LookScope(
          look: look,
          child: Center(child: child),
        ),
      ),
    ),
  );

  testWidgets('capitals and tilt are only for the eye', (tester) async {
    await show(tester, const AppText('Größe', TextRole.title));
    expect(find.text('GRÖSSE'), findsOneWidget);
    expect(find.bySemanticsLabel('Größe'), findsOneWidget);
    expect(find.byType(Transform), findsOneWidget);
    await show(tester, const AppText('Größe', TextRole.title), textScale: 2);
    expect(find.byType(Transform), findsNothing);
    await show(
      tester,
      const AppText('Größe', TextRole.title),
      look: AppLook.clear,
    );
    expect(find.text('Größe'), findsOneWidget);
  });

  testWidgets('dark text inside of light text has no edge', (tester) async {
    List<Shadow>? edge() => tester
        .renderObject<RenderParagraph>(find.byType(RichText))
        .text
        .style!
        .shadows;
    Widget inLightText(Color? color) => Builder(
      builder: (context) => DefaultTextStyle(
        style: AppText.styleOf(context, TextRole.overlay),
        child: AppText('A', TextRole.body, color: color),
      ),
    );
    await show(tester, inLightText(null));
    expect(edge(), isEmpty);
    await show(tester, const AppText('A', TextRole.overlay));
    expect(edge(), isNotEmpty);
  });

  test('SAFE-7 the star behind Talk never reaches the stop button', () async {
    const size = 100.0, border = 40.0;
    for (final room in [8.0, 12.0, 20.0]) {
      final recorder = PictureRecorder();
      AppLook.comic
          .talk(
            color: const Color(0xFFFFFFFF),
            isTalking: true,
            level: 1,
            room: room,
          )
          .createBoxPainter()
          .paint(
            Canvas(recorder),
            const Offset(border, border),
            const ImageConfiguration(size: Size.square(size)),
          );
      final width = (size + 2 * border).round();
      final image = await recorder.endRecording().toImage(width, width);
      final pixels = (await image.toByteData())!;
      int highest = width;
      for (var y = width - 1; y >= 0; y--) {
        for (var x = 0; x < width; x++) {
          if (pixels.getUint8((y * width + x) * 4 + 3) > 0) highest = y;
        }
      }
      expect(highest, greaterThan(border - room), reason: 'room $room');
      expect(highest, lessThan(border), reason: 'visible with room $room');
    }
  });

  group('a pressed button', () {
    const button = Tappable(
      label: 'Go',
      onTap: _nothing,
      child: Surface(
        kind: SurfaceKind.button,
        color: Color(0xFFFFFFFF),
        width: 100,
        height: 50,
      ),
    );
    Matrix4? shift(WidgetTester tester) => tester
        .widget<AnimatedContainer>(find.byType(AnimatedContainer))
        .transform;
    double opacity(WidgetTester tester) =>
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity;

    for (final (name, look, reducedMotion, isShifted) in [
      ('sinks in the comic look', AppLook.comic, false, true),
      ('gets pale with reduced motion', AppLook.comic, true, false),
      ('gets pale in the clear look', AppLook.clear, false, false),
    ]) {
      testWidgets(name, (tester) async {
        await show(tester, button, look: look, reducedMotion: reducedMotion);
        expect(shift(tester), Matrix4.identity());
        expect(opacity(tester), 1);
        final finger = await tester.startGesture(
          tester.getCenter(find.byType(Tappable)),
        );
        await tester.pump(const Duration(milliseconds: 200));
        expect(shift(tester) == Matrix4.identity(), !isShifted);
        expect(opacity(tester) == 1, isShifted);
        await finger.up();
        await tester.pumpAndSettle();
        expect(shift(tester), Matrix4.identity());
      });
    }
  });
}

void _nothing() {}
