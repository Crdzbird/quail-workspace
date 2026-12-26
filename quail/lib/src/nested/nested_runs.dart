/// Horizontal runs of the dark modules of an [n] by [n] grid where [dark]
/// holds, as rectangles (left, top, width, height) of [pitch] per module
/// from [origin] on both axes (ADR 0071).
List<(double, double, double, double)> moduleRuns(
  int n,
  bool Function(int x, int y) dark,
  double origin,
  double pitch,
) {
  final runs = <(double, double, double, double)>[];
  for (var y = 0; y < n; y++) {
    var x = 0;
    while (x < n) {
      final start = x;
      while (x < n && dark(x, y)) {
        x++;
      }
      if (x > start) {
        runs.add((
          origin + start * pitch,
          origin + y * pitch,
          (x - start) * pitch,
          pitch,
        ));
      }
      x = x == start ? x + 1 : x;
    }
  }
  return runs;
}
