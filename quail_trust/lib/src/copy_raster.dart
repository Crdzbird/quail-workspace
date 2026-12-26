import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:quail_trust/src/qr_copy_code.dart';

/// [code] at [pixelsPerCell] pixels per patch cell with a [quietZone] of
/// modules, as 8-bit gray (ADR 0079).
QrRaster copyRaster(QrCopyCode code, int pixelsPerCell, int quietZone) {
  final n = code.code.size;
  final m = code.cellsPerModule * pixelsPerCell;
  final w = (n + 2 * quietZone) * m;
  final gray = Uint8List(w * w)..fillRange(0, w * w, 255);
  final start = (quietZone + code.boxStart) * m;
  for (var y = 0; y < w; y++) {
    for (var x = 0; x < w; x++) {
      final (mx, my) = (x ~/ m - quietZone, y ~/ m - quietZone);
      final outside = mx < 0 || my < 0 || mx >= n || my >= n;
      if (outside) continue;
      final cleared = code.hidden[my * n + mx] == 1;
      final cx = (x - start) ~/ pixelsPerCell;
      final cy = (y - start) ~/ pixelsPerCell;
      final dark = cleared
          ? code.pattern[cy * code.side + cx] == 1
          : code.code.isDark(mx, my);
      gray[y * w + x] = dark ? 0 : 255;
    }
  }
  return QrRaster(width: w, height: w, gray: gray);
}
