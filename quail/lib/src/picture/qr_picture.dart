import 'dart:typed_data';

import 'package:meta/meta.dart';

/// A picture code (ADR 0064): every module split into 3 by 3 sub-cells,
/// [cells] of them across (1 dark), whether quail read it back, and the
/// protection level used: 0 keeps each module's centre sub-cell, 1 its
/// centre cross, 2 the whole module (a plain code).
@immutable
final class QrPicture {
  /// Creates a picture code.
  const factory({
    required int side,
    required Uint8List cells,
    required int protection,
    required bool reads,
  }) = QrPicture._;

  const new _({
    required this.side,
    required this.cells,
    required this.protection,
    required this.reads,
  });

  /// Sub-cells across.
  final int side;

  /// Sub-cells row by row, 1 dark.
  final Uint8List cells;

  /// 0 centre, 1 cross, 2 whole modules.
  final int protection;

  /// Whether quail's reader read the result.
  final bool reads;

  /// [scale] pixels per sub-cell with a [quietZone] of modules, as 8-bit
  /// gray (255 light).
  ({Uint8List gray, int width}) rasterize(int scale, {int quietZone = 4}) {
    final pad = 3 * quietZone * scale;
    final width = side * scale + 2 * pad;
    final gray = Uint8List(width * width)..fillRange(0, width * width, 255);
    for (var y = 0; y < side; y++) {
      for (var x = 0; x < side; x++) {
        if (cells[y * side + x] == 0) {
          continue;
        }
        for (var j = 0; j < scale; j++) {
          final row = (pad + y * scale + j) * width + pad;
          gray.fillRange(row + x * scale, row + (x + 1) * scale, 0);
        }
      }
    }
    return (gray: gray, width: width);
  }
}
