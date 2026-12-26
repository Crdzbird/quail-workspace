import 'dart:typed_data';

/// Paints a disc of [radius] pixels at ([cx], [cy]) into the [width] wide
/// [gray] raster in [ink] (0 dark, 255 light).
void paintBlot(
  Uint8List gray,
  int width,
  double cx,
  double cy,
  double radius,
  int ink,
) {
  final height = gray.length ~/ width;
  final r2 = radius * radius;
  for (var y = (cy - radius).floor(); y <= (cy + radius).ceil(); y++) {
    for (var x = (cx - radius).floor(); x <= (cx + radius).ceil(); x++) {
      final dx = x + 0.5 - cx;
      final dy = y + 0.5 - cy;
      if (x >= 0 &&
          y >= 0 &&
          x < width &&
          y < height &&
          dx * dx + dy * dy <= r2) {
        gray[y * width + x] = ink;
      }
    }
  }
}

/// Marks the modules of an [n] by [n] grid whose centres lie within
/// [radius] modules of ([cx], [cy]); returns how many were newly marked.
int markCovered(Uint8List covered, int n, double cx, double cy, double radius) {
  var added = 0;
  for (var y = 0; y < n; y++) {
    for (var x = 0; x < n; x++) {
      final dx = x + 0.5 - cx;
      final dy = y + 0.5 - cy;
      if (covered[y * n + x] == 0 && dx * dx + dy * dy <= radius * radius) {
        covered[y * n + x] = 1;
        added++;
      }
    }
  }
  return added;
}
