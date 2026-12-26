import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_pixel_format.dart';

int _at(FrameView f, int x, int y) {
  final cx = x < 0 ? 0 : (x >= f.width ? f.width - 1 : x);
  final cy = y < 0 ? 0 : (y >= f.height ? f.height - 1 : y);
  final i = cy * f.rowStride + cx * f.format.bytesPerPixel;
  return switch (f.format) {
    QrPixelFormat.gray8 => f.pixels[i],
    _ => (f.pixels[i] * 77 + f.pixels[i + 1] * 150 + f.pixels[i + 2] * 29) >> 8,
  };
}

/// Mean brightness of [f], 0 to 1, over the square of [radius] pixels
/// around ([x], [y]).
double lumaAround(FrameView f, double x, double y, int radius) {
  var sum = 0;
  var n = 0;
  for (var j = -radius; j <= radius; j++) {
    for (var i = -radius; i <= radius; i++) {
      sum += _at(f, x.floor() + i, y.floor() + j);
      n++;
    }
  }
  return sum / n / 255;
}
