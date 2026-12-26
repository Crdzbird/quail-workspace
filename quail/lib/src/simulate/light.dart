import 'dart:math';
import 'dart:typed_data';

import 'package:quail/src/simulate/gray.dart';

double _gauss(Random r) =>
    sqrt(-2 * log(1 - r.nextDouble())) * cos(2 * pi * r.nextDouble());

/// [g] in dim light: brightness scaled by [level] (1 full, near 0 dark)
/// with sensor noise of [noise] gray levels.
Gray dim(Gray g, double level, Random random, {double noise = 4}) {
  final px = Uint8List(g.px.length);
  for (var i = 0; i < px.length; i++) {
    px[i] = clampByte(g.px[i] * level + _gauss(random) * noise);
  }
  return (px: px, w: g.w, h: g.h);
}

/// [g] with a glare spot: a bright Gaussian highlight of [strength] (0 to
/// 1) a third of the way down, as wide as half the image.
Gray glare(Gray g, double strength) {
  final px = Uint8List(g.px.length);
  final cx = g.w * 0.55;
  final cy = g.h * 0.35;
  final s = g.w * 0.22;
  for (var y = 0; y < g.h; y++) {
    for (var x = 0; x < g.w; x++) {
      final d2 = (x - cx) * (x - cx) + (y - cy) * (y - cy);
      final spot = strength * exp(-d2 / (2 * s * s));
      final v = g.px[y * g.w + x];
      px[y * g.w + x] = clampByte(v + (255 - v) * spot);
    }
  }
  return (px: px, w: g.w, h: g.h);
}
