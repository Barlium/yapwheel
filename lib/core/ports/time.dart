/// Time that only moves forward. Never the wall clock, which can jump.
abstract interface class MonotonicClock {
  Duration get elapsed;
}

/// A pending callback of a [Scheduler].
abstract interface class ScheduledTask {
  void cancel();
}

abstract interface class Scheduler {
  ScheduledTask after(Duration delay, void Function() callback);

  ScheduledTask every(Duration interval, void Function() callback);
}
