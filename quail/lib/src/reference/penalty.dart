import 'package:quail/src/reference/matrix_builder.dart';

const int _outside = 1 << 28;

List<(bool, int)> _runs(MatrixBuilder m, int line, {required bool row}) {
  final runs = <(bool, int)>[];
  for (var i = 0; i < m.size; i++) {
    final dark = row ? m.isDark(i, line) : m.isDark(line, i);
    if (runs.isNotEmpty && runs.last.$1 == dark) {
      runs.last = (dark, runs.last.$2 + 1);
      continue;
    }
    runs.add((dark, 1));
  }
  return runs;
}

int _before(List<(bool, int)> runs, int k) =>
    k <= 1 ? _outside : runs[k - 1].$2;

int _after(List<(bool, int)> runs, int k) =>
    k + 5 >= runs.length - 1 ? _outside : runs[k + 5].$2;

int _linePenalty(List<(bool, int)> runs) {
  var score = 0;
  for (final (_, length) in runs) {
    score += length >= 5 ? 3 + length - 5 : 0;
  }
  for (var k = 0; k + 4 < runs.length; k++) {
    final n = runs[k].$2;
    final core =
        runs[k].$1 &&
        runs[k + 1].$2 == n &&
        runs[k + 2].$2 == 3 * n &&
        runs[k + 3].$2 == n &&
        runs[k + 4].$2 == n;
    if (core && (_before(runs, k) >= 4 * n || _after(runs, k) >= 4 * n)) {
      score += 40;
    }
  }
  return score;
}

/// Penalty N1 + N2 + N3 + N4 of the symbol as drawn (ADR 0005 rule 5).
int penalty(MatrixBuilder m) {
  var score = 0;
  for (var line = 0; line < m.size; line++) {
    score +=
        _linePenalty(_runs(m, line, row: true)) +
        _linePenalty(_runs(m, line, row: false));
  }
  var dark = 0;
  for (var y = 0; y < m.size; y++) {
    for (var x = 0; x < m.size; x++) {
      final color = m.isDark(x, y);
      dark += color ? 1 : 0;
      final square =
          x + 1 < m.size &&
          y + 1 < m.size &&
          m.isDark(x + 1, y) == color &&
          m.isDark(x, y + 1) == color &&
          m.isDark(x + 1, y + 1) == color;
      score += square ? 3 : 0;
    }
  }
  final total = m.size * m.size;
  return score + 10 * ((20 * dark - 10 * total).abs() ~/ total);
}
