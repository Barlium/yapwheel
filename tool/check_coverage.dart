import 'dart:io';

/// Fails when the line coverage in coverage/lcov.info is too low.
/// Generated translations do not count.
void main() {
  const minimumCore = 95.0, minimumTotal = 80.0;
  final core = _Counter(), total = _Counter();
  var file = '';
  for (final line in File('coverage/lcov.info').readAsLinesSync()) {
    if (line.startsWith('SF:')) file = line.substring(3);
    if (!line.startsWith('DA:') || file.contains('l10n/')) continue;
    final hit = !line.endsWith(',0');
    total.add(hit);
    if (file.contains('lib/core/')) core.add(hit);
  }
  stdout.writeln('lib/core: ${core.percent.toStringAsFixed(1)} %');
  stdout.writeln('total:    ${total.percent.toStringAsFixed(1)} %');
  if (core.percent < minimumCore || total.percent < minimumTotal) {
    stderr.writeln('Coverage is below $minimumCore % / $minimumTotal %.');
    exitCode = 1;
  }
}

class _Counter {
  int _lines = 0, _hit = 0;

  void add(bool hit) {
    _lines++;
    if (hit) _hit++;
  }

  double get percent => _lines == 0 ? 100 : 100 * _hit / _lines;
}
