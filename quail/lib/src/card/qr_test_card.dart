import 'package:meta/meta.dart';
import 'package:quail/src/card/card_levels.dart';
import 'package:quail/src/card/qr_card_cell.dart';
import 'package:quail/src/card/qr_card_row.dart';

/// A printable chart that measures what a phone's camera can still read
/// (ADR 0083): rows of codes whose modules get smaller, whose contrast
/// falls, whose printed blur grows and, optionally, whose shapes get
/// fancier, on an A4 page printed at 100%.
@immutable
final class QrTestCard {
  /// The standard card: size, contrast and blur rows of eight codes, and
  /// a shape row when [shapes] is true.
  factory standard({bool shapes = true}) => QrTestCard._([
    for (final (i, mm) in cardSizes.indexed)
      QrCardCell(row: QrCardRow.size, column: i + 1, moduleMm: mm),
    for (final (i, c) in cardContrasts.indexed)
      QrCardCell(
        row: QrCardRow.contrast,
        column: i + 1,
        moduleMm: cardBaseModuleMm,
        contrast: c,
      ),
    for (final (i, b) in cardBlurs.indexed)
      QrCardCell(
        row: QrCardRow.blur,
        column: i + 1,
        moduleMm: cardBaseModuleMm,
        blurMm: b,
      ),
    if (shapes)
      for (final (i, s) in cardShapes.indexed)
        QrCardCell(
          row: QrCardRow.shape,
          column: i + 1,
          moduleMm: cardShapeModuleMm,
          shape: s,
        ),
  ]);

  const new _(this.cells);

  /// Every cell, row by row.
  final List<QrCardCell> cells;

  /// Page width in millimetres (A4).
  double get widthMm => 210;

  /// Page height in millimetres (A4).
  double get heightMm => 297;

  /// Side of the square each code is centred in, in millimetres.
  double get boxMm => 24;

  /// The rows on the card, in order.
  List<QrCardRow> get rows => [
    for (final r in QrCardRow.values)
      if (cells.any((c) => c.row == r)) r,
  ];

  /// The top-left corner of [cell]'s box, in millimetres.
  ({double x, double y}) boxOf(QrCardCell cell) => (
    x: 9 + (cell.column - 1) * boxMm,
    y: 44 + rows.indexOf(cell.row) * (boxMm + 16),
  );

  /// Where a code [side] millimetres wide goes to sit centred in [cell]'s
  /// box, in millimetres.
  ({double x, double y}) codeOrigin(QrCardCell cell, double side) {
    final box = boxOf(cell);
    return (x: box.x + (boxMm - side) / 2, y: box.y + (boxMm - side) / 2);
  }

  /// The cell whose payload is [payload], or null.
  QrCardCell? cellOf(String payload) =>
      cells.where((c) => c.payload == payload).firstOrNull;
}
