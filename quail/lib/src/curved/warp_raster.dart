import 'dart:typed_data';

import 'package:quail/src/api/qr_raster.dart';

/// [dark] sampled over [bounds] (millimetres) at [pixelsPerMm], two by two
/// samples a pixel, as 8-bit gray (ADR 0070).
QrRaster warpRaster(
  bool Function(double x, double y) dark,
  ({double left, double top, double width, double height}) bounds,
  double pixelsPerMm,
) {
  final w = (bounds.width * pixelsPerMm).ceil();
  final h = (bounds.height * pixelsPerMm).ceil();
  final gray = Uint8List(w * h);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      var light = 0;
      for (var j = 0; j < 2; j++) {
        for (var i = 0; i < 2; i++) {
          final px = bounds.left + (x + (i + 0.5) / 2) / pixelsPerMm;
          final py = bounds.top + (y + (j + 0.5) / 2) / pixelsPerMm;
          light += dark(px, py) ? 0 : 1;
        }
      }
      gray[y * w + x] = light * 255 ~/ 4;
    }
  }
  return QrRaster(width: w, height: h, gray: gray);
}
