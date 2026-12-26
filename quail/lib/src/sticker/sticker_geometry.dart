import 'package:quail/src/geometry/qr_homography.dart';

/// A point in pixels.
typedef Spot = ({double x, double y});

/// The corners of the [n] by [n] symbol mapped by [h], grown by [margin]
/// modules on every side (ADR 0074).
List<Spot> grownQuad(QrHomography h, int n, double margin) => [
  for (final (u, v) in [(-1, -1), (1, -1), (1, 1), (-1, 1)])
    h.map(
      (n / 2 + u * (n / 2 + margin)) / n,
      (n / 2 + v * (n / 2 + margin)) / n,
    ),
];

/// Whether ([x], [y]) lies inside the convex quadrilateral [q].
bool insideQuad(List<Spot> q, double x, double y) {
  var sign = 0;
  for (var i = 0; i < 4; i++) {
    final a = q[i];
    final b = q[(i + 1) % 4];
    final cross = (b.x - a.x) * (y - a.y) - (b.y - a.y) * (x - a.x);
    final s = cross > 0 ? 1 : (cross < 0 ? -1 : 0);
    if (s != 0 && sign != 0 && s != sign) {
      return false;
    }
    sign = s == 0 ? sign : s;
  }
  return true;
}
