import 'dart:math';

import 'package:meta/meta.dart';

/// A cross-stitch chart of a code (ADR 0080): one full cross stitch in
/// black on light fabric per dark cell, the quiet zone left as bare
/// fabric. Make one with `stitchChart`.
@immutable
final class QrStitchChart {
  /// Creates a chart.
  const factory({
    required int side,
    required List<bool> cells,
    int fabricCount,
    int strands,
  }) = QrStitchChart._;

  const new _({
    required this.side,
    required this.cells,
    this.fabricCount = 14,
    this.strands = 2,
  });

  /// The chart's symbol for a black cross stitch.
  static const String symbol = 'X';

  /// Metres in one skein of stranded cotton.
  static const double skeinMetres = 8;

  /// Strands in one skein's thread.
  static const int skeinStrands = 6;

  /// The chart's side in cells, quiet zone included.
  final int side;

  /// The cells row by row, true where a stitch goes.
  final List<bool> cells;

  /// Stitches per inch of the fabric, such as 14 for 14-count Aida.
  final int fabricCount;

  /// Strands of floss stitched together.
  final int strands;

  /// Whether the cell at column [x], row [y] gets a stitch.
  bool stitched(int x, int y) => cells[y * side + x];

  /// How many cross stitches the chart has.
  int get stitches => cells.where((c) => c).length;

  /// The side of one cell in millimetres.
  double get cellMm => 25.4 / fabricCount;

  /// The finished side in millimetres, quiet zone included.
  double get sideMm => side * cellMm;

  /// Floss needed in metres, as [strands] strands together: two
  /// diagonals on the front and two cell sides on the back per stitch,
  /// with nothing for thread ends or waste.
  double get threadMetres => stitches * cellMm * (2 * sqrt2 + 2) / 1000;

  /// Skeins needed when each is split into single strands.
  int get skeins =>
      (threadMetres * strands / (skeinMetres * skeinStrands)).ceil();
}
