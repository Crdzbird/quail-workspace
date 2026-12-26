/// Whether ([x], [y]) is inside the [polygons] by the even-odd rule.
bool insidePolygons(List<List<(double, double)>> polygons, double x, double y) {
  var inside = false;
  for (final p in polygons) {
    for (var i = 0, j = p.length - 1; i < p.length; j = i++) {
      final (xi, yi) = p[i];
      final (xj, yj) = p[j];
      if ((yi > y) != (yj > y) && x < (xj - xi) * (y - yi) / (yj - yi) + xi) {
        inside = !inside;
      }
    }
  }
  return inside;
}

/// The share of the box from ([x0], [y0]) to ([x1], [y1]) inside the
/// [polygons], sampled on an [n] by [n] grid.
double coverage(
  List<List<(double, double)>> polygons,
  double x0,
  double y0,
  double x1,
  double y1, {
  int n = 32,
}) {
  var hits = 0;
  for (var j = 0; j < n; j++) {
    for (var i = 0; i < n; i++) {
      final x = x0 + (i + 0.5) * (x1 - x0) / n;
      final y = y0 + (j + 0.5) * (y1 - y0) / n;
      hits += insidePolygons(polygons, x, y) ? 1 : 0;
    }
  }
  return hits / (n * n);
}
