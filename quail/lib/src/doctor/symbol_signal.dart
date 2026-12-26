import 'dart:math';

import 'package:quail/src/geometry/qr_homography.dart';
import 'package:quail/src/reader/qr_point.dart';
import 'package:quail/src/simulate/gray.dart';

/// What the modules of a found symbol look like in a photo, all 0 to 1:
/// the paper's brightness, the contrast between ink and paper, the 10th
/// percentile of module modulation, and the share of modules washed out
/// with their whole neighbourhood (glare).
typedef SymbolSignal = ({
  double light,
  double contrast,
  double modulation,
  double washed,
});

double _at(List<double> sorted, double share) =>
    sorted[(share * (sorted.length - 1)).round()];

double _mean(Gray g, double x, double y, int r) {
  var sum = 0.0;
  for (var j = -r; j <= r; j++) {
    for (var i = -r; i <= r; i++) {
      sum += sample(g, x + i, y + j);
    }
  }
  return sum / ((2 * r + 1) * (2 * r + 1)) / 255;
}

/// Samples every module centre of the [n] by [n] symbol whose outer
/// corners in [g] are [corners], and a ring of quiet zone around it.
SymbolSignal symbolSignal(Gray g, List<QrPoint> corners, int n) {
  final h = QrHomography.fromCorners(corners);
  final [c0, c1, _, c3] = corners;
  final pitch =
      (sqrt(pow(c1.x - c0.x, 2) + pow(c1.y - c0.y, 2)) +
          sqrt(pow(c3.x - c0.x, 2) + pow(c3.y - c0.y, 2))) /
      2 /
      n;
  final r = (pitch / 6).floor();
  double at(double mx, double my) {
    final p = h.map(mx / n, my / n);
    return _mean(g, p.x, p.y, r);
  }

  final m = [
    for (var y = 0; y < n; y++)
      for (var x = 0; x < n; x++) at(x + 0.5, y + 0.5),
  ];
  final quiet = [
    for (var i = -1; i <= n; i++) ...[
      at(i + 0.5, -0.5),
      at(i + 0.5, n + 0.5),
      at(-0.5, i + 0.5),
    ],
  ];
  final light = _at([...m, ...quiet]..sort(), 0.95);
  final dark = _at([...m]..sort(), 0.05);
  final double contrast = max(0, light - dark);
  final mid = (light + dark) / 2;
  final scale = contrast == 0 ? 0.0 : 2 / contrast;
  final mods = [for (final v in m) (v - mid).abs() * scale]..sort();
  var washed = 0;
  for (var y = 1; y < n - 1; y++) {
    for (var x = 1; x < n - 1; x++) {
      double low = 1;
      for (var j = -1; j <= 1; j++) {
        for (var i = -1; i <= 1; i++) {
          low = min(low, m[(y + j) * n + x + i]);
        }
      }
      washed += low > mid + contrast / 4 ? 1 : 0;
    }
  }
  return (
    light: light,
    contrast: contrast,
    modulation: _at(mods, 0.10),
    washed: washed / ((n - 2) * (n - 2)),
  );
}
