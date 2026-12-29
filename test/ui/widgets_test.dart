import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/ui/app_slider.dart';
import 'package:yapwheel/ui/svg_path.dart';
import 'package:yapwheel/ui/tappable.dart';

void main() {
  test('SVG paths: absolute, relative, arcs, curves, closing', () {
    expect(
      parseSvgPath('M1 2h3v4l-1-1H2V9z').getBounds(),
      const Rect.fromLTRB(1, 2, 4, 9),
    );
    final circle = parseSvgPath('M4 2a2 2 0 1 1-4 0 2 2 0 0 1 4 0z');
    expect(circle.getBounds().height, closeTo(4, .01));
    expect(
      parseSvgPath('m1 1 2 2c0 0 1 1 2 2M8 8 9 9L10 10').getBounds(),
      const Rect.fromLTRB(1, 1, 10, 10),
    );
    expect(() => parseSvgPath('M0 0q1 1 2 2'), throwsFormatException);
  });

  testWidgets('a button works by touch, key and screen reader', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Shortcuts(
          shortcuts: WidgetsApp.defaultShortcuts,
          child: Center(
            child: Tappable(
              label: 'Go',
              onTap: () => taps++,
              child: const SizedBox.square(dimension: 48),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Go'));
    Focus.of(tester.element(find.byType(GestureDetector))).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    tester.semantics.tap(find.semantics.byLabel('Go'));
    expect(taps, 3);
    await tester.pumpAndSettle();
  });

  testWidgets('the slider moves in steps and stays in range', (tester) async {
    var value = 40;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: StatefulBuilder(
          builder: (context, setState) => AppSlider(
            label: 'Level',
            value: value,
            min: 10,
            max: 100,
            step: 10,
            format: (value) => '$value %',
            onChanged: (next) => setState(() => value = next),
          ),
        ),
      ),
    );
    final node = find.semantics.byLabel('Level');
    tester.semantics.increase(node);
    await tester.pump();
    expect(value, 50);
    tester.semantics.decrease(node);
    await tester.pump();
    expect(value, 40);
    await tester.drag(find.byType(AppSlider), const Offset(900, 0));
    expect(value, 100);
    await tester.tapAt(const Offset(1, 300));
    expect(value, 10);
  });
}
