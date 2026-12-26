import 'dart:math';

List<double> _solve(List<List<double>> a, List<double> b) {
  final n = b.length;
  final m = [
    for (var i = 0; i < n; i++) [...a[i], b[i]],
  ];
  for (var c = 0; c < n; c++) {
    var p = c;
    for (var r = c + 1; r < n; r++) {
      p = m[r][c].abs() > m[p][c].abs() ? r : p;
    }
    final t = m[c];
    m[c] = m[p];
    m[p] = t;
    if (m[c][c].abs() < 1e-12) return List.filled(n, 0);
    for (var r = 0; r < n; r++) {
      final f = r == c ? 0.0 : m[r][c] / m[c][c];
      for (var k = c; k <= n; k++) {
        m[r][k] -= f * m[c][k];
      }
    }
  }
  return [for (var i = 0; i < n; i++) m[i][n] / m[i][i]];
}

/// How well [samples] of a patch [side] cells across follow its [expected]
/// tones (1 light) through any symmetric blur (ADR 0079): the multiple
/// correlation, 0 to 1, of the samples with each inner cell's tone and the
/// mean tones of its four edge and four corner neighbours. A camera's blur
/// mixes neighbours and fits the model; a copy's flipped and merged cells
/// do not.
double copyScore(List<double> samples, List<double> expected, int side) {
  final rows = <List<double>>[];
  final ys = <double>[];
  double e(int x, int y) => expected[y * side + x];
  for (var y = 1; y < side - 1; y++) {
    for (var x = 1; x < side - 1; x++) {
      final edge = (e(x - 1, y) + e(x + 1, y) + e(x, y - 1) + e(x, y + 1)) / 4;
      final corner =
          (e(x - 1, y - 1) +
              e(x + 1, y - 1) +
              e(x - 1, y + 1) +
              e(x + 1, y + 1)) /
          4;
      rows.add([1, e(x, y), edge, corner]);
      ys.add(samples[y * side + x]);
    }
  }
  final ata = [
    for (var i = 0; i < 4; i++)
      [
        for (var j = 0; j < 4; j++)
          rows.fold<double>(0, (s, r) => s + r[i] * r[j]),
      ],
  ];
  final aty = [
    for (var i = 0; i < 4; i++)
      [for (var k = 0; k < rows.length; k++) rows[k][i] * ys[k]]
          .reduce((a, b) => a + b),
  ];
  final w = _solve(ata, aty);
  final mean = ys.reduce((a, b) => a + b) / ys.length;
  var (res, tot) = (0.0, 0.0);
  for (var k = 0; k < rows.length; k++) {
    final fit =
        w[0] + w[1] * rows[k][1] + w[2] * rows[k][2] + w[3] * rows[k][3];
    res += (ys[k] - fit) * (ys[k] - fit);
    tot += (ys[k] - mean) * (ys[k] - mean);
  }
  return tot == 0 ? 0 : sqrt(max(0, 1 - res / tot));
}

/// The plain correlation of [a] and [b], -1 to 1, 0 when either is flat.
double plainCorrelation(List<double> a, List<double> b) {
  final n = a.length;
  final ma = a.reduce((p, q) => p + q) / n;
  final mb = b.reduce((p, q) => p + q) / n;
  var (ab, aa, bb) = (0.0, 0.0, 0.0);
  for (var i = 0; i < n; i++) {
    ab += (a[i] - ma) * (b[i] - mb);
    aa += (a[i] - ma) * (a[i] - ma);
    bb += (b[i] - mb) * (b[i] - mb);
  }
  return aa == 0 || bb == 0 ? 0 : ab / sqrt(aa * bb);
}
