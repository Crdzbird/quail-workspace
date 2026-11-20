import 'dart:typed_data';

import 'package:quail/src/api/qr_raster.dart';
import 'package:quail/src/reader/frame_view.dart';

/// A gray frame of [raster] on a light page [pad] pixels wide.
FrameView paddedFrame(QrRaster raster, int pad) {
  final width = raster.width + 2 * pad;
  final height = raster.height + 2 * pad;
  final pixels = Uint8List(width * height)..fillRange(0, width * height, 255);
  for (var y = 0; y < raster.height; y++) {
    final from = y * raster.width;
    pixels.setRange(
      (y + pad) * width + pad,
      (y + pad) * width + pad + raster.width,
      raster.gray,
      from,
    );
  }
  return FrameView(pixels: pixels, width: width, height: height);
}
