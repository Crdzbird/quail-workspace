import 'package:quail/src/maker/stl_mesh.dart';

/// Adds the quad [a] [b] [c] [d] to [out] as two triangles.
void addQuad(List<Triangle> out, Vertex a, Vertex b, Vertex c, Vertex d) => out
  ..add((a, b, c))
  ..add((a, c, d));

/// Adds a vertical wall along [p0] to [p1] from [lo] to [hi], facing
/// right of the direction of travel.
void addWall(
  List<Triangle> out,
  (double, double) p0,
  (double, double) p1,
  double lo,
  double hi,
) => addQuad(
  out,
  (p0.$1, p0.$2, lo),
  (p1.$1, p1.$2, lo),
  (p1.$1, p1.$2, hi),
  (p0.$1, p0.$2, hi),
);
