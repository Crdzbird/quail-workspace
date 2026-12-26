import 'dart:math';
import 'dart:typed_data';

import 'package:quail_flutter/quail_flutter.dart';

const int _side = 360;

void _paste(Uint8List px, QrRaster r, int cut, int at, {bool shadow = false}) {
  final w = r.width - 2 * cut;
  for (var y = 0; y < w + 4; y++) {
    for (var x = 0; x < w + 4; x++) {
      final i = (at + y) * _side + at + x;
      final inside = x < w && y < w;
      final shade = shadow && !inside && x >= 3 && y >= 3;
      px[i] = inside
          ? r.gray[(y + cut) * r.width + x + cut]
          : (shade ? px[i] * 55 ~/ 100 : px[i]);
    }
  }
}

QrRaster _code(String text, int ppm) =>
    const QrRenderer().geometry(const QrEncoder().encode(text)).rasterize(ppm);

/// Two photos of a poster for the sticker-swap demo: as printed, and with
/// a sticker of another code stuck over its code, slightly off and
/// casting a shadow.
Map<String, FrameView> stickerPhotos() {
  final random = Random(3);
  Uint8List poster() => Uint8List.fromList([
    for (var i = 0; i < _side * _side; i++)
      (150 +
              50 * sin(i % _side / 23) * cos(i ~/ _side / 31) +
              (random.nextDouble() - 0.5) * 50)
          .round()
          .clamp(0, 255),
  ]);
  final legit = _code('https://cafe.example/menu/table/42', 5);
  final honest = poster();
  _paste(honest, legit, 0, (_side - legit.width) ~/ 2);
  final swapped = poster();
  _paste(swapped, legit, 0, (_side - legit.width) ~/ 2);
  final evil = _code('https://evil.example/pay', 5);
  _paste(swapped, evil, 10, (_side - evil.width) ~/ 2 + 30, shadow: true);
  return {
    'as printed': FrameView(pixels: honest, width: _side, height: _side),
    'with a sticker': FrameView(pixels: swapped, width: _side, height: _side),
  };
}
