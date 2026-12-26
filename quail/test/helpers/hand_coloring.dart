import 'dart:math';

import 'package:quail/internal.dart';
import 'package:quail/quail.dart';

/// A photo of [page] coloured by hand at [scale] pixels a cell: every
/// marked cell but those in [skip], and the cells in [extra], filled with
/// a crayon of uneven grey. Each fill is a rectangle of [cover] of the
/// cell's area at a random place inside it, then stretched past each
/// edge by up to [overshoot] of a cell; about one pixel in ten of a fill
/// stays paper. The photo is blurred by [blurRadius] pixels.
FrameView handColor(
  QrColorInPage page, {
  int scale = 10,
  Set<(int, int)> skip = const {},
  Set<(int, int)> extra = const {},
  double cover = 1,
  double overshoot = 0,
  int blurRadius = 1,
  int seed = 1,
}) {
  final random = Random(seed);
  final r = colorInRaster(page, pixelsPerModule: scale);
  final px = r.gray;
  final q = page.quietZone;
  final cells = [
    for (var y = 0; y < page.size; y++)
      for (var x = 0; x < page.size; x++)
        if ((page.marked(x, y) && !skip.contains((x, y))) ||
            extra.contains((x, y)))
          (x, y),
  ];
  for (final (x, y) in cells) {
    final side = sqrt(cover);
    double edge() => random.nextDouble() * overshoot;
    final (x0, y0) = (random.nextDouble(), random.nextDouble());
    final left = (1 - side) * x0 - edge();
    final top = (1 - side) * y0 - edge();
    final right = (1 - side) * x0 + side + edge();
    final bottom = (1 - side) * y0 + side + edge();
    for (
      var j = ((y + q + top) * scale).round();
      j < (y + q + bottom) * scale;
      j++
    ) {
      for (
        var i = ((x + q + left) * scale).round();
        i < (x + q + right) * scale;
        i++
      ) {
        if (random.nextDouble() > 0.1) {
          px[j * r.width + i] = min(
            px[j * r.width + i],
            40 + random.nextInt(50),
          );
        }
      }
    }
  }
  final g = blur((px: px, w: r.width, h: r.height), blurRadius);
  return FrameView(pixels: g.px, width: g.w, height: g.h);
}
