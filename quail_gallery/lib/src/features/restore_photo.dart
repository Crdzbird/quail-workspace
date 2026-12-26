import 'dart:typed_data';

import 'package:quail_flutter/quail_flutter.dart';

/// The payload of the restoration demo.
const String restoreText = 'https://example.com/menu/table/12';

/// The demo's original code: version 4 at level M.
QrCode restoreOriginal() =>
    const QrEncoder(options: EncodeOptions(minVersion: 4, boostEcc: false))
        .encode(restoreText);

/// A photo of [code] with ink blots and scuffs over its data, 6 pixels a
/// module, softened as a phone camera would.
FrameView restorePhoto(QrCode code) {
  final r = const QrRenderer().geometry(code).rasterize(6);
  final w = r.width;
  final px = Uint8List.fromList(r.gray);
  const spots = [(70, 80, 0), (120, 110, 255), (95, 150, 0), (150, 160, 255)];
  for (final (sx, sy, ink) in spots) {
    for (var y = sy; y < sy + 14; y++) {
      px.fillRange(y * w + sx, y * w + sx + 14, ink);
    }
  }
  final soft = Uint8List(px.length);
  for (var i = 0; i < px.length; i++) {
    final x = i % w;
    final right = x + 1 < w ? px[i + 1] : px[i];
    soft[i] = (px[i] * 3 + right) ~/ 4;
  }
  return FrameView(pixels: soft, width: w, height: r.height);
}

/// [code] as a clean frame of 6 pixels a module, to paint.
FrameView cleanFrame(QrCode code) {
  final r = const QrRenderer().geometry(code).rasterize(6);
  return FrameView(pixels: r.gray, width: r.width, height: r.height);
}
