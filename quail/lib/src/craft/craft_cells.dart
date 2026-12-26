import 'package:quail/src/reference/qr_code.dart';

/// The cells of [code] inside a light border of [quietZone] modules, row
/// by row, true where the cell is dark (ADR 0080).
List<bool> craftCells(QrCode code, int quietZone) {
  if (quietZone < 0) {
    throw ArgumentError.value(quietZone, 'quietZone', 'must not be negative');
  }
  final n = code.size;
  final side = n + 2 * quietZone;
  bool dark(int x, int y) =>
      x >= 0 && y >= 0 && x < n && y < n && code.isDark(x, y);
  return [
    for (var y = 0; y < side; y++)
      for (var x = 0; x < side; x++) dark(x - quietZone, y - quietZone),
  ];
}
