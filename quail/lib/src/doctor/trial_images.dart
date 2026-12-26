import 'dart:math';
import 'dart:typed_data';

import 'package:quail/src/simulate/blur.dart';
import 'package:quail/src/simulate/gray.dart';

Gray _map(Gray g, int Function(int i) f) => (
  px: Uint8List.fromList([for (var i = 0; i < g.px.length; i++) f(i)]),
  w: g.w,
  h: g.h,
);

/// [g] with dark and light swapped.
Gray invertGray(Gray g) => _map(g, (i) => 255 - g.px[i]);

/// [g] flipped left to right.
Gray mirrorGray(Gray g) =>
    _map(g, (i) => g.px[i - i % g.w + g.w - 1 - i % g.w]);

/// [g] smoothed against sensor noise, then stretched so its 2nd and 98th
/// brightness percentiles become black and white.
Gray stretchGray(Gray g) {
  final soft = blur(g, 1);
  final sorted = [...soft.px]..sort();
  final lo = sorted[(sorted.length * 0.02).floor()];
  final hi = sorted[(sorted.length * 0.98).floor()];
  final span = max(1, hi - lo);
  return _map(soft, (i) => clampByte((soft.px[i] - lo) * 255 / span));
}

/// [g] with slow changes of light removed: each pixel against a heavily
/// blurred copy, so a highlight or a shadow no longer hides the modules.
Gray flattenGray(Gray g) {
  final background = blur(g, max(4, min(g.w, g.h) ~/ 16));
  return _map(g, (i) => clampByte(128 + (g.px[i] - background.px[i]) * 2.0));
}

/// [g] with its edges steepened by an unsharp mask.
Gray sharpenGray(Gray g) {
  final soft = blur(g, 2);
  return _map(g, (i) => clampByte(g.px[i] + (g.px[i] - soft.px[i]) * 3.0));
}

/// [g] enlarged [k] times with bilinear filtering.
Gray enlargeGray(Gray g, int k) {
  final w = g.w * k;
  final px = Uint8List(w * g.h * k);
  for (var y = 0; y < g.h * k; y++) {
    for (var x = 0; x < w; x++) {
      px[y * w + x] = clampByte(sample(g, (x + 0.5) / k, (y + 0.5) / k));
    }
  }
  return (px: px, w: w, h: g.h * k);
}
