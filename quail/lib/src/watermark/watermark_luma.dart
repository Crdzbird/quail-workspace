import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_pixel_format.dart';

int _at(FrameView f, int x, int y) {
  final cx = x.clamp(0, f.width - 1);
  final cy = y.clamp(0, f.height - 1);
  final i = cy * f.rowStride + cx * f.format.bytesPerPixel;
  return switch (f.format) {
    QrPixelFormat.gray8 => f.pixels[i],
    _ => (f.pixels[i] * 77 + f.pixels[i + 1] * 150 + f.pixels[i + 2] * 29) >> 8,
  };
}

/// The brightness of [f] at ([x], [y]), 0 to 255, filtered bilinearly
/// between pixel centres.
double lumaAt(FrameView f, double x, double y) {
  final x0 = (x - 0.5).floor();
  final y0 = (y - 0.5).floor();
  final fx = x - 0.5 - x0;
  final fy = y - 0.5 - y0;
  final top = _at(f, x0, y0) * (1 - fx) + _at(f, x0 + 1, y0) * fx;
  final bottom = _at(f, x0, y0 + 1) * (1 - fx) + _at(f, x0 + 1, y0 + 1) * fx;
  return top * (1 - fy) + bottom * fy;
}
