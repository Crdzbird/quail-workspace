import 'package:quail_flutter/quail_flutter.dart';

/// [page] as printed at [scale] pixels a cell, with every marked cell but
/// those in [skip] coloured in a crayon grey that leaves a margin of a
/// tenth of a cell, as a stand-in for a photo of a coloured page.
FrameView colorInPhoto(
  QrColorInPage page, {
  Set<(int, int)> skip = const {},
  int scale = 8,
}) {
  final r = colorInRaster(page, pixelsPerModule: scale);
  final px = r.gray;
  final q = page.quietZone;
  final edge = scale ~/ 10;
  for (var y = 0; y < page.size; y++) {
    for (var x = 0; x < page.size; x++) {
      if (!page.marked(x, y) || skip.contains((x, y))) {
        continue;
      }
      for (var j = edge; j < scale - edge; j++) {
        final row = ((y + q) * scale + j) * r.width + (x + q) * scale;
        px.fillRange(row + edge, row + scale - edge, 70);
      }
    }
  }
  return FrameView(pixels: px, width: r.width, height: r.height);
}
