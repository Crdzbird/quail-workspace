import 'dart:typed_data';

import 'package:quail/src/curved/qr_warp.dart';
import 'package:quail/src/reader/frame_view.dart';

const int _k = 3;

/// What a camera at the eye of [from] sees of a print whose dark points
/// are [dark] (ADR 0070): [pixels] square over [span] millimetres of the
/// view plane, three by three samples a pixel; anything off the print is
/// light.
FrameView warpView(
  bool Function(double x, double y) dark,
  QrWarp from,
  double span,
  int pixels,
) {
  final px = Uint8List(pixels * pixels);
  final step = span / pixels;
  for (var y = 0; y < pixels; y++) {
    for (var x = 0; x < pixels; x++) {
      var light = 0;
      for (var j = 0; j < _k; j++) {
        for (var i = 0; i < _k; i++) {
          final u = (x + (i + 0.5) / _k) * step - span / 2;
          final v = (y + (j + 0.5) / _k) * step - span / 2;
          final p = from.toPrint(u, v);
          light += p == null || !dark(p.x, p.y) ? 1 : 0;
        }
      }
      px[y * pixels + x] = (light * 255 / (_k * _k)).round();
    }
  }
  return FrameView(pixels: px, width: pixels, height: pixels);
}
