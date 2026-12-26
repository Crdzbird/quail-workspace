import 'dart:math';
import 'dart:typed_data';

import 'package:quail/src/api/qr_raster.dart';
import 'package:quail/src/craft/qr_brick_plan.dart';
import 'package:quail/src/craft/shade_raster.dart';

/// [plan] as it looks built, seen from above, [pixelsPerStud] pixels a
/// stud (ADR 0080): black and white plates with grey gaps where plates
/// meet, and round studs with a shadowed rim and a highlight on the top
/// left.
QrRaster brickPreview(QrBrickPlan plan, {int pixelsPerStud = 12}) {
  final side = plan.side;
  final owner = Int32List(side * side);
  for (var k = 0; k < plan.parts.length; k++) {
    final p = plan.parts[k];
    for (var j = p.y; j < p.y + p.height; j++) {
      owner.fillRange(j * side + p.x, j * side + p.x + p.width, k);
    }
  }
  int shade(double x, double y) {
    final (cx, cy) = (x.floor(), y.floor());
    final part = plan.parts[owner[cy * side + cx]];
    final (u, v) = (x - cx, y - cy);
    final base = part.dark ? 38 : 226;
    final gap =
        (u < 0.04 && !part.covers(cx - 1, cy)) ||
        (u > 0.96 && !part.covers(cx + 1, cy)) ||
        (v < 0.04 && !part.covers(cx, cy - 1)) ||
        (v > 0.96 && !part.covers(cx, cy + 1));
    final r = sqrt(pow(u - 0.5, 2) + pow(v - 0.5, 2));
    return gap
        ? (part.dark ? 20 : 175)
        : r > 0.3
        ? base
        : r > 0.26
        ? (part.dark ? 12 : 170)
        : u + v < 0.75
        ? (part.dark ? 85 : 250)
        : base;
  }

  final width = side * pixelsPerStud;
  return shadeRaster(width, width, pixelsPerStud.toDouble(), shade);
}
