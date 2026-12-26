import 'package:quail/src/api/qr_raster.dart';
import 'package:quail/src/craft/craft_cells.dart';
import 'package:quail/src/craft/shade_raster.dart';
import 'package:quail/src/reference/qr_code.dart';

int _grain(int cx, int cy, int tx, int ty) {
  final h = (cx * 73856093) ^ (cy * 19349663) ^ (tx * 83492791) ^ (ty * 6151);
  return (h & 0x7fffffff) % 21 - 10;
}

/// [code] as it looks built from blocks, seen from above, [pixelsPerBlock]
/// pixels a block (ADR 0080): black and white blocks with a lit top and
/// left edge, a shaded bottom and right edge, and a grain of four by four
/// texels on each face, inside a border of [quietZone] light blocks.
QrRaster blockPreview(
  QrCode code, {
  int quietZone = 2,
  int pixelsPerBlock = 8,
}) {
  final side = code.size + 2 * quietZone;
  final cells = craftCells(code, quietZone);
  int shade(double x, double y) {
    final (cx, cy) = (x.floor(), y.floor());
    final (u, v) = (x - cx, y - cy);
    final base = cells[cy * side + cx] ? 34 : 218;
    final edge = u < 0.08 || v < 0.08
        ? 30
        : u > 0.92 || v > 0.92
        ? -30
        : 0;
    final grain = _grain(cx, cy, (u * 4).floor(), (v * 4).floor());
    return (base + edge + grain).clamp(0, 255);
  }

  final width = side * pixelsPerBlock;
  return shadeRaster(width, width, pixelsPerBlock.toDouble(), shade);
}
