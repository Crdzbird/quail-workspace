import 'dart:typed_data';

import 'package:quail/src/simulate/gray.dart';

Uint8List _pass(Uint8List src, int w, int h, int r, {required bool rows}) {
  final out = Uint8List(src.length);
  final span = 2 * r + 1;
  final lines = rows ? h : w;
  final length = rows ? w : h;
  int at(int line, int i) {
    final k = i < 0 ? 0 : (i >= length ? length - 1 : i);
    return rows ? src[line * w + k] : src[k * w + line];
  }

  for (var line = 0; line < lines; line++) {
    var sum = 0;
    for (var i = -r; i <= r; i++) {
      sum += at(line, i);
    }
    for (var i = 0; i < length; i++) {
      out[rows ? line * w + i : i * w + line] = (sum / span).round();
      sum += at(line, i + r + 1) - at(line, i - r);
    }
  }
  return out;
}

/// [g] blurred by three box passes of [radius] pixels each way, close to a
/// Gaussian of the same spread.
Gray blur(Gray g, int radius) {
  if (radius <= 0) {
    return g;
  }
  var px = g.px;
  for (var i = 0; i < 3; i++) {
    px = _pass(px, g.w, g.h, radius, rows: true);
    px = _pass(px, g.w, g.h, radius, rows: false);
  }
  return (px: px, w: g.w, h: g.h);
}
