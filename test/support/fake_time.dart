import 'package:fake_async/fake_async.dart';
import 'package:yapwheel/core/ports/time.dart';
import 'package:yapwheel/platform/io/system_time.dart';

/// Runs [body] with time that only moves on [FakeTime.advance].
void inFakeTime(void Function(FakeTime time) body) =>
    fakeAsync((async) => body(FakeTime(async)));

class FakeTime implements MonotonicClock {
  FakeTime(this._async);

  final FakeAsync _async;
  final Scheduler scheduler = const SystemScheduler();

  @override
  Duration get elapsed => _async.elapsed;

  int get ms => elapsed.inMilliseconds;

  void advance(int milliseconds) =>
      _async.elapse(Duration(milliseconds: milliseconds));

  /// The app hangs: time passes, then everything overdue runs at once.
  void hang(int milliseconds) => _async
    ..elapseBlocking(Duration(milliseconds: milliseconds))
    ..elapse(Duration.zero);

  /// Runs everything that is waiting without moving the clock.
  void settle() => _async.flushMicrotasks();
}
