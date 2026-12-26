import 'dart:typed_data';

import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_pixel_format.dart';

int _luma(FrameView f, int x, int y) {
  final i = y * f.rowStride + x * f.format.bytesPerPixel;
  return switch (f.format) {
    QrPixelFormat.gray8 => f.pixels[i],
    _ => (f.pixels[i] * 77 + f.pixels[i + 1] * 150 + f.pixels[i + 2] * 29) >> 8,
  };
}

/// [image] resampled to [side] by [side] brightness values from 0 to 1,
/// centre cropped to a square and stretched to the full range, for the
/// sub-cells of a picture code (ADR 0064).
Float64List pictureTones(FrameView image, int side) {
  final crop = image.width < image.height ? image.width : image.height;
  final ox = (image.width - crop) ~/ 2;
  final oy = (image.height - crop) ~/ 2;
  final tones = Float64List(side * side);
  for (var y = 0; y < side; y++) {
    for (var x = 0; x < side; x++) {
      final sx = ox + ((x + 0.5) * crop / side).floor();
      final sy = oy + ((y + 0.5) * crop / side).floor();
      tones[y * side + x] = _luma(image, sx, sy) / 255;
    }
  }
  var lo = 1.0;
  var hi = 0.0;
  for (final t in tones) {
    lo = t < lo ? t : lo;
    hi = t > hi ? t : hi;
  }
  final span = hi - lo < 1e-6 ? 1.0 : hi - lo;
  for (var i = 0; i < tones.length; i++) {
    tones[i] = (tones[i] - lo) / span;
  }
  return tones;
}
