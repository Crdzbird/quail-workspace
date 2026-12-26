import 'package:quail/src/craft/craft_cells.dart';
import 'package:quail/src/craft/qr_stitch_chart.dart';
import 'package:quail/src/reference/qr_code.dart';

/// [code] as a cross-stitch chart (ADR 0080): a stitch on every dark
/// module, a bare border of [quietZone] cells, for fabric of
/// [fabricCount] stitches per inch worked with [strands] strands.
QrStitchChart stitchChart(
  QrCode code, {
  int quietZone = 4,
  int fabricCount = 14,
  int strands = 2,
}) => QrStitchChart(
  side: code.size + 2 * quietZone,
  cells: craftCells(code, quietZone),
  fabricCount: fabricCount,
  strands: strands,
);
