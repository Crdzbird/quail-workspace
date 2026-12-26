import 'dart:typed_data';

import 'package:quail_flutter/quail_flutter.dart';

FrameView _frame(Uint8List px, int w) =>
    FrameView(pixels: px, width: w, height: px.length ~/ w);

/// Photos of one code with a fault each, for the scan doctor's demo:
/// clean, in dim light, light on dark, mirrored, far away, and scratched
/// until a live scanner stops reading it.
Map<String, FrameView> doctorPhotos() {
  final code = const QrEncoder().encode('https://example.com/doctor');
  final r = const QrRenderer().geometry(code).rasterize(8);
  final (w, g) = (r.width, r.gray);
  final far = Uint8List((w ~/ 6) * (w ~/ 6));
  for (var i = 0; i < far.length; i++) {
    final (x, y) = (i % (w ~/ 6) * 6, i ~/ (w ~/ 6) * 6);
    var sum = 0;
    for (var j = 0; j < 36; j++) {
      sum += g[(y + j ~/ 6) * w + x + j % 6];
    }
    far[i] = sum ~/ 36;
  }
  final scratched = Uint8List.fromList(g);
  for (var i = 0; decodeFrame(_frame(scratched, w)).results.isNotEmpty; i++) {
    final (x, y) = (104 + i * 37 % 80, 104 + i * 53 % 80);
    for (var j = 0; j < 144; j++) {
      scratched[(y + j ~/ 12) * w + x + j % 12] = i.isEven ? 0 : 255;
    }
  }
  return {
    'clean': _frame(g, w),
    'in dim light': _frame(
      Uint8List.fromList([for (final v in g) v * 6 ~/ 100]),
      w,
    ),
    'light on dark': _frame(
      Uint8List.fromList([for (final v in g) 255 - v]),
      w,
    ),
    'mirrored': _frame(
      Uint8List.fromList([
        for (var i = 0; i < g.length; i++) g[i - i % w + w - 1 - i % w],
      ]),
      w,
    ),
    'far away': _frame(far, w ~/ 6),
    'scratched': _frame(scratched, w),
  };
}
