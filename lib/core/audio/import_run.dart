import 'dart:async';

/// Thrown inside an import after the user stopped it. Not a failure.
class ImportCancelled implements Exception {
  const ImportCancelled();
}

/// One import on its way: how far it is, and whether the user stopped it.
class ImportRun {
  ImportRun(this.name, {this.onChange});

  /// The coming name of the sound.
  final String name;
  final void Function()? onChange;
  static const _rounding = 1e-6;

  final _cancelled = Completer<void>();
  double _from = 0;
  double _until = 1;

  /// From 0 to 100, never goes back.
  int percent = 0;

  bool get isCancelled => _cancelled.isCompleted;
  Future<void> get whenCancelled => _cancelled.future;

  void cancel() {
    if (!isCancelled) _cancelled.complete();
  }

  /// What comes now fills the bar up to [until], from 0 to 1.
  void startPart(double until) {
    _from = percent / 100;
    _until = until;
  }

  /// [share] of the current part, from 0 to 1.
  void report(double share) {
    if (isCancelled || !share.isFinite) return;
    final done = _from + (_until - _from) * share.clamp(0, 1);
    // 0.45 must not become 44 %.
    final next = (done * 100 + _rounding).floor();
    if (next <= percent) return;
    percent = next;
    onChange?.call();
  }

  /// The result of [work], or [ImportCancelled] as soon as the user stops.
  Future<T> unlessCancelled<T>(Future<T> work) => Future.any([
    work,
    whenCancelled.then((_) => throw const ImportCancelled()),
  ]);
}
