import 'dart:typed_data';

import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_pixel_format.dart';
import 'package:quail/src/simulate/gray.dart';

/// The brightness of every pixel of [photo] as a grayscale image, read
/// as stored (the crop and rotation of [photo] are ignored).
Gray photoGray(FrameView photo) {
  final w = photo.width;
  final h = photo.height;
  final px = Uint8List(w * h);
  final b = photo.format.bytesPerPixel;
  final (r, bl) = photo.format == QrPixelFormat.bgra8888 ? (2, 0) : (0, 2);
  final src = photo.pixels;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final i = y * photo.rowStride + x * b;
      px[y * w + x] = b == 1
          ? src[i]
          : (src[i + r] * 77 + src[i + 1] * 150 + src[i + bl] * 29) >> 8;
    }
  }
  return (px: px, w: w, h: h);
}

/// [g] as a frame the reader takes.
FrameView grayFrame(Gray g) => FrameView(pixels: g.px, width: g.w, height: g.h);
