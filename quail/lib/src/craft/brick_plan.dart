import 'package:quail/src/craft/brick_plates.dart';
import 'package:quail/src/craft/craft_cells.dart';
import 'package:quail/src/craft/qr_brick_part.dart';
import 'package:quail/src/craft/qr_brick_plan.dart';
import 'package:quail/src/reference/qr_code.dart';

/// [code] as plates on a baseplate (ADR 0080), one stud per module with a
/// light border of [quietZone] studs. Going row by row, each stud not yet
/// covered gets the largest of [plates] (short side, long side, largest
/// first) that fits, lying across before standing down, over studs of
/// its colour that no plate covers yet. A 1x1 plate always fits.
QrBrickPlan brickPlan(
  QrCode code, {
  int quietZone = 2,
  List<(int, int)> plates = brickPlates,
}) {
  final cells = craftCells(code, quietZone);
  final side = code.size + 2 * quietZone;
  final taken = List<bool>.filled(side * side, false);
  bool fits(int x, int y, int w, int h, bool dark) {
    if (x + w > side || y + h > side) {
      return false;
    }
    for (var j = y; j < y + h; j++) {
      for (var i = x; i < x + w; i++) {
        if (taken[j * side + i] || cells[j * side + i] != dark) {
          return false;
        }
      }
    }
    return true;
  }

  final parts = <QrBrickPart>[];
  for (var y = 0; y < side; y++) {
    for (var x = 0; x < side; x++) {
      if (taken[y * side + x]) {
        continue;
      }
      final dark = cells[y * side + x];
      final (w, h) = [
        for (final (a, b) in [...plates, (1, 1)]) ...[(b, a), (a, b)],
      ].firstWhere((s) => fits(x, y, s.$1, s.$2, dark));
      for (var j = y; j < y + h; j++) {
        taken.fillRange(j * side + x, j * side + x + w, true);
      }
      parts.add(QrBrickPart(x: x, y: y, width: w, height: h, dark: dark));
    }
  }
  return QrBrickPlan(side: side, parts: parts);
}
