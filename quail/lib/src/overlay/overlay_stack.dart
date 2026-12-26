import 'dart:math';
import 'dart:typed_data';

import 'package:quail/src/simulate/gray.dart';

/// [a] and [b], both [width] pixels square, stacked: each pixel the
/// darker of [a] and [b] moved by [dx] and [dy], sampled bilinearly with
/// clear outside.
Uint8List stackShares(
  Uint8List a,
  Uint8List b,
  int width,
  double dx,
  double dy,
) {
  final g = (px: b, w: width, h: width);
  final out = Uint8List(width * width);
  for (var y = 0; y < width; y++) {
    for (var x = 0; x < width; x++) {
      final moved = sample(g, x + 0.5 - dx, y + 0.5 - dy);
      out[y * width + x] = min(a[y * width + x], clampByte(moved));
    }
  }
  return out;
}
