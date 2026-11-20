import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

const _w = 240;
const _h = 160;

/// An upright 240 x 160 frame with one code.
Uint8List upright() {
  final px = Uint8List(_w * _h)..fillRange(0, _w * _h, 230);
  final r = const QrRenderer()
      .geometry(const QrEncoder().encode('ov'))
      .rasterize(4);
  for (var y = 0; y < r.height; y++) {
    px.setRange(
      (20 + y) * _w + 30,
      (20 + y) * _w + 30 + r.width,
      r.gray,
      y * r.width,
    );
  }
  return px;
}

/// [up] as a sensor that needs [rotation] clockwise to be upright.
(Uint8List, int, int) sensor(Uint8List up, int rotation) {
  final turns = rotation ~/ 90;
  final sw = turns.isOdd ? _h : _w;
  final sh = turns.isOdd ? _w : _h;
  final out = Uint8List(sw * sh);
  for (var y = 0; y < sh; y++) {
    for (var x = 0; x < sw; x++) {
      final (ux, uy) = switch (turns) {
        1 => (sh - 1 - y, x),
        2 => (sw - 1 - x, sh - 1 - y),
        3 => (y, sw - 1 - x),
        _ => (x, y),
      };
      out[y * sw + x] = up[uy * _w + ux];
    }
  }
  return (out, sw, sh);
}

/// A decoded image of gray pixels.
Future<ui.Image> grayImage(Uint8List gray, int w, int h) async {
  final rgba = Uint8List(w * h * 4);
  for (var i = 0; i < gray.length; i++) {
    rgba.fillRange(4 * i, 4 * i + 3, gray[i]);
    rgba[4 * i + 3] = 255;
  }
  final buffer = await ui.ImmutableBuffer.fromUint8List(rgba);
  final descriptor = ui.ImageDescriptor.raw(
    buffer,
    width: w,
    height: h,
    pixelFormat: ui.PixelFormat.rgba8888,
  );
  final frame = await (await descriptor.instantiateCodec()).getNextFrame();
  return frame.image;
}
