import 'dart:typed_data';

import 'package:quail/src/simulate/gray.dart';

/// [g] scaled down by [scale] (0 to 1) with area averaging, as a camera
/// sees a code from farther away.
Gray shrink(Gray g, double scale) {
  final w = (g.w * scale).round();
  final h = (g.h * scale).round();
  final px = Uint8List(w * h);
  final step = 1 / scale;
  for (var y = 0; y < h; y++) {
    final y0 = (y * step).floor();
    final y1 = ((y + 1) * step).ceil().clamp(y0 + 1, g.h);
    for (var x = 0; x < w; x++) {
      final x0 = (x * step).floor();
      final x1 = ((x + 1) * step).ceil().clamp(x0 + 1, g.w);
      var sum = 0;
      for (var j = y0; j < y1; j++) {
        for (var i = x0; i < x1; i++) {
          sum += g.px[j * g.w + i];
        }
      }
      px[y * w + x] = (sum / ((y1 - y0) * (x1 - x0))).round();
    }
  }
  return (px: px, w: w, h: h);
}
