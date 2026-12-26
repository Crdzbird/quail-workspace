import 'dart:math';

import 'package:quail/src/api/qr_raster.dart';
import 'package:quail/src/craft/shade_raster.dart';
import 'package:quail/src/tiling/qr_tile_pattern.dart';

/// A [width] by [height] pixel view of [pattern] repeated without end
/// (ADR 0091), [scale] pixels a module: the view's top left corner is at
/// ([originX], [originY]) in modules and the pattern is turned by
/// [angle] radians about it, so any crop of a printed roll can be drawn.
QrRaster tileRaster(
  QrTilePattern pattern, {
  required int width,
  required int height,
  double scale = 4,
  double angle = 0,
  double originX = 0,
  double originY = 0,
}) {
  final (c, s) = (cos(angle), sin(angle));
  return shadeRaster(
    width,
    height,
    scale,
    (x, y) => pattern.shade(originX + x * c - y * s, originY + x * s + y * c),
  );
}
