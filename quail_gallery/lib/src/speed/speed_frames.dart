import 'dart:math';
import 'dart:typed_data';

import 'package:quail/quail.dart';

/// A 1280 by 720 camera-like frame: light gray with sensor noise and, when
/// given, [code] in the middle.
FrameView frameWith(QrRaster? code) {
  const width = 1280;
  const height = 720;
  final noise = Random(7);
  final pixels = Uint8List(width * height);
  for (var i = 0; i < pixels.length; i++) {
    pixels[i] = 196 + noise.nextInt(9);
  }
  if (code != null) {
    final left = (width - code.width) ~/ 2;
    final top = (height - code.height) ~/ 2;
    for (var y = 0; y < code.height; y++) {
      final start = (top + y) * width + left;
      pixels.setRange(start, start + code.width, code.gray, y * code.width);
    }
  }
  return FrameView(pixels: pixels, width: width, height: height);
}
