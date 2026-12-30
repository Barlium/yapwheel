import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/audio/import_run.dart';

void main() {
  test('the parts fill one bar that never goes back', () {
    final seen = <int>[];
    late final ImportRun run;
    run = ImportRun('x', onChange: () => seen.add(run.percent));
    run
      ..startPart(.6)
      ..report(.5)
      ..report(.501)
      ..report(.2)
      ..report(double.nan)
      ..report(7)
      ..startPart(1)
      ..report(.5)
      ..report(1);
    expect(seen, [30, 60, 80, 100]);
  });

  test('stopping wins over the work and its late answer', () async {
    final run = ImportRun('x');
    final work = Completer<int>();
    final result = run.unlessCancelled(work.future);
    run
      ..cancel()
      ..cancel()
      ..report(1);
    await expectLater(result, throwsA(isA<ImportCancelled>()));
    work.completeError(StateError('late'));
    await pumpEventQueue();
    expect(run.percent, 0);
    expect(await ImportRun('y').unlessCancelled(Future.value(3)), 3);
  });
}
