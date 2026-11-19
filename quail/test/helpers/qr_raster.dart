import 'dart:io';
import 'dart:typed_data';

/// A gray8 raster of a QR matrix fixture.
typedef Raster = ({Uint8List pixels, int width, int height});

/// Reads a fixture of `0`/`1` rows and renders it as gray8 with [scale]
/// pixels per module and a quiet zone of [quiet] modules.
Raster rasterFixture(String path, {int scale = 4, int quiet = 4}) {
  final rows = File(path).readAsLinesSync().where((l) => l.isNotEmpty);
  final matrix = rows.toList();
  final side = (matrix.length + 2 * quiet) * scale;
  final pixels = Uint8List(side * side)..fillRange(0, side * side, 255);
  for (var y = 0; y < matrix.length; y++) {
    for (var x = 0; x < matrix[y].length; x++) {
      if (matrix[y][x] != '1') {
        continue;
      }
      for (var dy = 0; dy < scale; dy++) {
        final row = ((y + quiet) * scale + dy) * side;
        final start = row + (x + quiet) * scale;
        pixels.fillRange(start, start + scale, 0);
      }
    }
  }
  return (pixels: pixels, width: side, height: side);
}
