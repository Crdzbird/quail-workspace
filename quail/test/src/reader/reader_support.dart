import 'dart:typed_data';

import 'package:quail/quail.dart';

/// Renders [text] as a gray8 frame with [ppm] pixels per module.
FrameView renderFrame(
  String text, {
  int ppm = 4,
  EncodeOptions options = const EncodeOptions(),
  int frameId = 0,
}) {
  final code = QrEncoder(options: options).encode(text);
  final raster = const QrRenderer().geometry(code).rasterize(ppm);
  return FrameView(
    pixels: raster.gray,
    width: raster.width,
    height: raster.height,
    frameId: frameId,
  );
}

/// [gray] expanded to four bytes per pixel with [pad] extra bytes per row.
Uint8List toRgba(Uint8List gray, int width, int height, {int pad = 0}) {
  final stride = width * 4 + pad;
  final out = Uint8List(stride * height);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final v = gray[y * width + x];
      out
        ..[y * stride + x * 4] = v
        ..[y * stride + x * 4 + 1] = v
        ..[y * stride + x * 4 + 2] = v
        ..[y * stride + x * 4 + 3] = 255;
    }
  }
  return out;
}

/// A white [width] by [height] gray8 frame with the codes of [texts]
/// rendered at [ppm] and placed at [origins].
FrameView canvasFrame(
  int width,
  int height,
  List<String> texts,
  List<(int, int)> origins, {
  int ppm = 3,
}) {
  final pixels = Uint8List(width * height)..fillRange(0, width * height, 255);
  for (final (i, text) in texts.indexed) {
    final r = const QrRenderer()
        .geometry(const QrEncoder().encode(text))
        .rasterize(ppm);
    final (ox, oy) = origins[i];
    for (var y = 0; y < r.height; y++) {
      pixels.setRange(
        (oy + y) * width + ox,
        (oy + y) * width + ox + r.width,
        r.gray,
        y * r.width,
      );
    }
  }
  return FrameView(pixels: pixels, width: width, height: height);
}
