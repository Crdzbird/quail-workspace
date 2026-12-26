import 'dart:typed_data';

import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_pixel_format.dart';

/// [f] as 8-bit grey with BT.601 weights, as most scanners convert.
Uint8List grayOf(FrameView f) {
  final out = Uint8List(f.width * f.height);
  final bgr = f.format == QrPixelFormat.bgra8888;
  for (var y = 0; y < f.height; y++) {
    for (var x = 0; x < f.width; x++) {
      final i = y * f.rowStride + x * 4;
      final (r, b) = bgr
          ? (f.pixels[i + 2], f.pixels[i])
          : (f.pixels[i], f.pixels[i + 2]);
      out[y * f.width + x] = (r * 77 + f.pixels[i + 1] * 150 + b * 29) >> 8;
    }
  }
  return out;
}

/// Mean red, green and blue of [f], 0 to 255, over the square of [radius]
/// pixels around ([x], [y]), clamped to the frame.
(double, double, double) rgbAround(
  FrameView f,
  double x,
  double y,
  int radius,
) {
  final bgr = f.format == QrPixelFormat.bgra8888;
  var (r, g, b, n) = (0, 0, 0, 0);
  for (var j = -radius; j <= radius; j++) {
    for (var i = -radius; i <= radius; i++) {
      final cx = (x.floor() + i).clamp(0, f.width - 1);
      final cy = (y.floor() + j).clamp(0, f.height - 1);
      final at = cy * f.rowStride + cx * 4;
      r += f.pixels[at + (bgr ? 2 : 0)];
      g += f.pixels[at + 1];
      b += f.pixels[at + (bgr ? 0 : 2)];
      n++;
    }
  }
  return (r / n, g / n, b / n);
}
