import 'package:quail/src/maker/mesh_parts.dart';
import 'package:quail/src/maker/stl_mesh.dart';

/// A flat strip from [y0] to [y1], [z] thick, joining two grids whose
/// columns differ (ADR 0067): its bottom edge has a corner at every x of
/// [lower] and its top edge at every x of [upper], both running from 0
/// to the same width, so each grid's edges meet edges of the strip. Top
/// and bottom fan from the strip's centre.
List<Triangle> seamMesh(
  List<double> lower,
  List<double> upper,
  double y0,
  double y1,
  double z,
) {
  final width = lower.last;
  final rim = [
    for (final x in lower) (x, y0),
    for (final x in upper.reversed) (x, y1),
  ];
  final (cx, cy) = (width / 2, (y0 + y1) / 2);
  final out = <Triangle>[];
  for (var k = 0; k < rim.length; k++) {
    final (a, b) = (rim[k], rim[(k + 1) % rim.length]);
    out
      ..add(((cx, cy, z), (a.$1, a.$2, z), (b.$1, b.$2, z)))
      ..add(((cx, cy, 0), (b.$1, b.$2, 0), (a.$1, a.$2, 0)));
  }
  addWall(out, (width, y0), (width, y1), 0, z);
  addWall(out, (0, y1), (0, y0), 0, z);
  return out;
}
