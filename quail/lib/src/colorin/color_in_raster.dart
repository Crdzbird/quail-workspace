import 'dart:math';

import 'package:quail/src/api/qr_raster.dart';
import 'package:quail/src/colorin/qr_color_in_page.dart';
import 'package:quail/src/craft/shade_raster.dart';

/// [page] as it prints, [pixelsPerModule] pixels a cell (ADR 0081): grid
/// lines at 200 of 255 over the symbol, a dot at 190 a fifth of a cell
/// across in each cell to colour, the printed finder modules black, and
/// a white border.
QrRaster colorInRaster(QrColorInPage page, {int pixelsPerModule = 10}) {
  final q = page.quietZone;
  final n = page.size;
  int shade(double x, double y) {
    final (mx, my) = (x - q, y - q);
    final (cx, cy) = (mx.floor(), my.floor());
    if (mx < -0.04 || my < -0.04 || mx > n + 0.04 || my > n + 0.04) {
      return 255;
    }
    final inside = cx >= 0 && cy >= 0 && cx < n && cy < n;
    if (inside && page.prefilled(cx, cy)) {
      return 0;
    }
    final line =
        (mx - mx.roundToDouble()).abs() < 0.04 ||
        (my - my.roundToDouble()).abs() < 0.04;
    final dot = sqrt(pow(mx - cx - 0.5, 2) + pow(my - cy - 0.5, 2)) < 0.1;
    return line
        ? 200
        : inside && dot && page.marked(cx, cy)
        ? 190
        : 255;
  }

  final side = (n + 2 * q) * pixelsPerModule;
  return shadeRaster(side, side, pixelsPerModule.toDouble(), shade);
}
