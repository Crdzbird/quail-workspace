import 'package:quail/src/api/qr_geometry.dart';

/// The share of the symbol, [size] modules across, that [geometry] inks,
/// from 0 to 1 (ADR 0065): the core rasterizes it at [pixelsPerModule]
/// and every pixel inside the symbol counts by its darkness, so the
/// smoothed edges of round shapes count in part. The quiet zone is left
/// out.
double inkCoverage(QrGeometry geometry, int size, {int pixelsPerModule = 8}) {
  final raster = geometry.rasterize(pixelsPerModule);
  final origin = geometry.symbolOrigin(size);
  final x0 = (origin.x * pixelsPerModule).round();
  final y0 = (origin.y * pixelsPerModule).round();
  final side = size * pixelsPerModule;
  var dark = 0;
  for (var y = y0; y < y0 + side; y++) {
    final row = y * raster.width;
    for (var x = x0; x < x0 + side; x++) {
      dark += 255 - raster.gray[row + x];
    }
  }
  return dark / (255 * side * side);
}
