import 'dart:async';

import '../../core/ports/time.dart';

class SystemClock implements MonotonicClock {
  SystemClock() : _watch = Stopwatch()..start();

  final Stopwatch _watch;

  @override
  Duration get elapsed => _watch.elapsed;
}

class SystemScheduler implements Scheduler {
  const SystemScheduler();

  @override
  ScheduledTask after(Duration delay, void Function() callback) =>
      _TimerTask(Timer(delay, callback));

  @override
  ScheduledTask every(Duration interval, void Function() callback) =>
      _TimerTask(Timer.periodic(interval, (_) => callback()));
}

class _TimerTask implements ScheduledTask {
  _TimerTask(this._timer);

  final Timer _timer;

  @override
  void cancel() => _timer.cancel();
}
