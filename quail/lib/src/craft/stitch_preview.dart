import 'dart:math';

import 'package:quail/src/api/qr_raster.dart';
import 'package:quail/src/craft/qr_stitch_chart.dart';
import 'package:quail/src/craft/shade_raster.dart';

/// [chart] as it looks stitched, [pixelsPerCell] pixels a cell (ADR
/// 0080): light fabric with a darker hole at every cell corner, and on
/// each stitched cell an X of black thread from corner to corner, the
/// light fabric showing between its legs.
QrRaster stitchPreview(QrStitchChart chart, {int pixelsPerCell = 10}) {
  final side = chart.side;
  int shade(double x, double y) {
    final (cx, cy) = (x.floor(), y.floor());
    final (u, v) = (x - cx, y - cy);
    final hole = sqrt(
      pow(u - u.roundToDouble(), 2) + pow(v - v.roundToDouble(), 2),
    );
    final leg = min((u - v).abs(), (u + v - 1).abs()) / sqrt2;
    final thread = chart.stitched(cx, cy) && leg < 0.25;
    return thread
        ? (leg < 0.14 ? 40 : 62)
        : hole < 0.09
        ? 165
        : 228;
  }

  final width = side * pixelsPerCell;
  return shadeRaster(width, width, pixelsPerCell.toDouble(), shade);
}
