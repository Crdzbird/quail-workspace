/// Whether the closed polygon through [points] (x, y pairs) turns both
/// ways, so it is concave. Fewer than three vertices are not concave.
bool isConcave(List<int> points) {
  final n = points.length ~/ 2;
  var left = false;
  var right = false;
  for (var i = 0; i < n; i++) {
    final a = i * 2;
    final b = ((i + 1) % n) * 2;
    final c = ((i + 2) % n) * 2;
    final cross =
        (points[b] - points[a]) * (points[c + 1] - points[b + 1]) -
        (points[b + 1] - points[a + 1]) * (points[c] - points[b]);
    left = left || cross > 0;
    right = right || cross < 0;
  }
  return left && right;
}
