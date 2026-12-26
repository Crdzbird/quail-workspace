import 'package:quail/src/reference/qr_code.dart';

/// A point in millimetres.
typedef Vertex = (double, double, double);

/// A triangle, counter-clockwise seen from outside.
typedef Triangle = (Vertex, Vertex, Vertex);

/// A closed, outward facing mesh of [code] for 3D printing (ADR 0057): a
/// plate [baseMm] thick with dark modules raised [raiseMm], [moduleMm] per
/// module, x right and y up as the code reads from above. [quietZone]
/// must be 1 or more, so the plate's rim is level.
List<Triangle> codeMesh(
  QrCode code, {
  double moduleMm = 2,
  double baseMm = 2,
  double raiseMm = 1,
  int quietZone = 4,
}) {
  final side = code.size + 2 * quietZone;
  bool dark(int i, int j) {
    final (x, y) = (i - quietZone, j - quietZone);
    return x >= 0 &&
        y >= 0 &&
        x < code.size &&
        y < code.size &&
        code.modules[y * code.size + x] == 1;
  }

  double top(int i, int j) => dark(i, j) ? baseMm + raiseMm : baseMm;
  double px(int i) => i * moduleMm;
  double py(int j) => (side - j) * moduleMm;
  final out = <Triangle>[];
  void quad(Vertex a, Vertex b, Vertex c, Vertex d) => out
    ..add((a, b, c))
    ..add((a, c, d));
  void wall((double, double) p0, (double, double) p1, double lo, double hi) =>
      quad(
        (p0.$1, p0.$2, lo),
        (p1.$1, p1.$2, lo),
        (p1.$1, p1.$2, hi),
        (p0.$1, p0.$2, hi),
      );
  for (var j = 0; j < side; j++) {
    for (var i = 0; i < side; i++) {
      final (x0, x1, y0, y1) = (px(i), px(i + 1), py(j + 1), py(j));
      final z = top(i, j);
      quad((x0, y0, z), (x1, y0, z), (x1, y1, z), (x0, y1, z));
      quad((x0, y0, 0), (x0, y1, 0), (x1, y1, 0), (x1, y0, 0));
      for (final (ni, nj, p0, p1) in [
        (i - 1, j, (x0, y1), (x0, y0)),
        (i + 1, j, (x1, y0), (x1, y1)),
        (i, j - 1, (x1, y1), (x0, y1)),
        (i, j + 1, (x0, y0), (x1, y0)),
      ]) {
        final outside = ni < 0 || nj < 0 || ni >= side || nj >= side;
        final low = outside ? 0.0 : top(ni, nj);
        if (low < z) {
          wall(p0, p1, low, z);
        }
      }
    }
  }
  return out;
}
