import 'dart:math';

import 'package:quail/src/geometry/qr_homography.dart';
import 'package:quail/src/simulate/gray.dart';

/// How the light around one side of a symbol changes with distance
/// (ADR 0074), each as a share of the symbol's contrast: `edge`, the
/// largest change of the mean, plus the spread along the side, from 1 to
/// 3.5 modules out against the band next to the symbol; `outside`, the
/// same from 5 to 7.5 modules out; `shadow`, the deepest dip of the mean
/// below both the band next to the symbol and the band a module further
/// out, from 0.75 to 3.75 modules out.
typedef SideProfile = ({double edge, double outside, double shadow});

double _mean(List<double> v) => v.reduce((a, b) => a + b) / v.length;

double _spread(List<double> v) {
  final m = _mean(v);
  return sqrt(
    v.map((x) => (x - m) * (x - m)).reduce((a, b) => a + b) / v.length,
  );
}

/// The profiles of the four sides, top, right, bottom and left, of the
/// [n] by [n] symbol that [h] maps into [g], with ink to paper [contrast]
/// from 0 to 1.
List<SideProfile> quietProfiles(
  Gray g,
  QrHomography h,
  int n,
  double contrast,
) {
  final scale = max(contrast, 0.05);
  List<double> band(int side, double d) => [
    for (var i = 0; i <= 16; i++)
      switch ((side, n * (0.15 + 0.7 * i / 16))) {
        (0, final u) => h.map(u / n, -d / n),
        (1, final u) => h.map(1 + d / n, u / n),
        (2, final u) => h.map(u / n, 1 + d / n),
        (_, final u) => h.map(-d / n, u / n),
      },
  ].map((p) => sample(g, p.x, p.y) / 255).toList();

  SideProfile side(int s) {
    final bands = [for (var k = 0; k <= 28; k++) band(s, 0.5 + k / 4)];
    final means = bands.map(_mean).toList();
    double change(int from, int to) => [
      for (var k = from; k <= to; k++)
        (means[k] - means[0]).abs() + _spread(bands[k]),
    ].reduce(max);
    final dips = [
      for (var k = 1; k <= 13; k++)
        min(means[0] - means[k], means[k + 4] - means[k]),
    ];
    return (
      edge: change(2, 12) / scale,
      outside: change(18, 28) / scale,
      shadow: dips.reduce(max) / scale,
    );
  }

  return [for (var s = 0; s < 4; s++) side(s)];
}
