import 'package:quail/src/maker/braille_size.dart';
import 'package:quail/src/maker/dome_mesh.dart';
import 'package:quail/src/maker/mesh_parts.dart';
import 'package:quail/src/maker/stl_mesh.dart';

/// A closed mesh of a height field over the grid [xs] by [ys] (ADR
/// 0067), x right and y up, both ascending: cell `(i, j)` spans `xs[i]`
/// to `xs[i + 1]` and `ys[j]` to `ys[j + 1]`, has a flat top at
/// `top(i, j)`, a braille dot when [dot] says so, and a bottom at 0.
/// Walls drop to each lower neighbour; left and right of the grid to 0,
/// below it to [below] and above it to [above], so a side that meets
/// another part at that height stays open.
List<Triangle> gridMesh(
  List<double> xs,
  List<double> ys,
  double Function(int i, int j) top, {
  bool Function(int i, int j)? dot,
  double below = 0,
  double above = 0,
}) {
  final (nx, ny) = (xs.length - 1, ys.length - 1);
  double low(int i, int j) =>
      i < 0 || i >= nx ? 0 : (j < 0 ? below : (j >= ny ? above : top(i, j)));

  final out = <Triangle>[];
  for (var j = 0; j < ny; j++) {
    for (var i = 0; i < nx; i++) {
      final (x0, x1, y0, y1) = (xs[i], xs[i + 1], ys[j], ys[j + 1]);
      final z = top(i, j);
      if (dot != null && dot(i, j)) {
        out.addAll(
          dottedTile(
            x0,
            x1,
            y0,
            y1,
            z,
            BrailleSize.dotRadius,
            BrailleSize.dotHeight,
          ),
        );
      }
      if (dot == null || !dot(i, j)) {
        addQuad(out, (x0, y0, z), (x1, y0, z), (x1, y1, z), (x0, y1, z));
      }
      addQuad(out, (x0, y0, 0), (x0, y1, 0), (x1, y1, 0), (x1, y0, 0));
      for (final (ni, nj, p0, p1) in [
        (i - 1, j, (x0, y1), (x0, y0)),
        (i + 1, j, (x1, y0), (x1, y1)),
        (i, j + 1, (x1, y1), (x0, y1)),
        (i, j - 1, (x0, y0), (x1, y0)),
      ]) {
        final under = low(ni, nj);
        if (under < z) {
          addWall(out, p0, p1, under, z);
        }
      }
    }
  }
  return out;
}
