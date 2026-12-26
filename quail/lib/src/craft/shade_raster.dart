import 'dart:typed_data';

import 'package:quail/src/api/qr_raster.dart';

/// A [width] by [height] pixel raster of [shade], which gives the
/// brightness (0 dark to 255 light) at a point in units, drawn at [scale]
/// pixels per unit with two by two samples a pixel (ADR 0080).
QrRaster shadeRaster(
  int width,
  int height,
  double scale,
  int Function(double x, double y) shade,
) {
  final gray = Uint8List(width * height);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      var sum = 0;
      for (var j = 0; j < 2; j++) {
        for (var i = 0; i < 2; i++) {
          sum += shade(
            (x + (i + 0.5) / 2) / scale,
            (y + (j + 0.5) / 2) / scale,
          );
        }
      }
      gray[y * width + x] = sum ~/ 4;
    }
  }
  return QrRaster(width: width, height: height, gray: gray);
}
