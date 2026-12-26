import 'dart:typed_data';

import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_pixel_format.dart';

/// Summed area tables of an image shrunk to at most 256 pixels on its long
/// side (ADR 0053): `edges` of local contrast and `luma` of brightness, so
/// any square's mean costs four lookups. `scale` maps back to the image.
typedef BusyMap = ({
  Float64List edges,
  Float64List luma,
  int w,
  int h,
  double scale,
});

int _luma(FrameView f, int x, int y) {
  final stride = f.rowStride;
  return switch (f.format) {
    QrPixelFormat.gray8 => f.pixels[y * stride + x],
    _ =>
      (f.pixels[y * stride + 4 * x] * 77 +
              f.pixels[y * stride + 4 * x + 1] * 150 +
              f.pixels[y * stride + 4 * x + 2] * 29) >>
          8,
  };
}

/// The busy map of [frame], gray or RGBA.
BusyMap busyMap(FrameView frame) {
  final long = frame.width > frame.height ? frame.width : frame.height;
  final scale = long > 256 ? long / 256 : 1.0;
  final w = (frame.width / scale).floor();
  final h = (frame.height / scale).floor();
  final gray = Uint8List(w * h);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      gray[y * w + x] = _luma(frame, (x * scale).floor(), (y * scale).floor());
    }
  }
  final edges = Float64List((w + 1) * (h + 1));
  final luma = Float64List((w + 1) * (h + 1));
  for (var y = 0; y < h; y++) {
    var rowE = 0.0;
    var rowL = 0.0;
    for (var x = 0; x < w; x++) {
      final v = gray[y * w + x];
      final dx = x + 1 < w ? (gray[y * w + x + 1] - v).abs() : 0;
      final dy = y + 1 < h ? (gray[(y + 1) * w + x] - v).abs() : 0;
      rowE += (dx + dy) / 510;
      rowL += v / 255;
      edges[(y + 1) * (w + 1) + x + 1] = edges[y * (w + 1) + x + 1] + rowE;
      luma[(y + 1) * (w + 1) + x + 1] = luma[y * (w + 1) + x + 1] + rowL;
    }
  }
  return (edges: edges, luma: luma, w: w, h: h, scale: scale);
}

/// Mean of summed area [table] over the [side] square at ([x], [y]).
double squareMean(Float64List table, int w, int x, int y, int side) {
  final s = w + 1;
  final sum =
      table[(y + side) * s + x + side] -
      table[y * s + x + side] -
      table[(y + side) * s + x] +
      table[y * s + x];
  return sum / (side * side);
}
