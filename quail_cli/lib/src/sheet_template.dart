import 'package:meta/meta.dart';

/// A sheet of labels in millimetres (ADR 0058): the page, the grid, the
/// label size, the first label's top left corner and the step between
/// labels.
@immutable
final class SheetTemplate {
  /// Creates a template.
  const factory({
    required double pageWidth,
    required double pageHeight,
    required int columns,
    required int rows,
    required double labelWidth,
    required double labelHeight,
    required double left,
    required double top,
    required double pitchX,
    required double pitchY,
  }) = SheetTemplate._;

  const new _({
    required this.pageWidth,
    required this.pageHeight,
    required this.columns,
    required this.rows,
    required this.labelWidth,
    required this.labelHeight,
    required this.left,
    required this.top,
    required this.pitchX,
    required this.pitchY,
  });

  /// Page width.
  final double pageWidth;

  /// Page height.
  final double pageHeight;

  /// Labels across.
  final int columns;

  /// Labels down.
  final int rows;

  /// Label width.
  final double labelWidth;

  /// Label height.
  final double labelHeight;

  /// Left edge of the first column.
  final double left;

  /// Top edge of the first row.
  final double top;

  /// Step from one column to the next.
  final double pitchX;

  /// Step from one row to the next.
  final double pitchY;

  /// Labels per page.
  int get perPage => columns * rows;

  /// Top left corner of label [index] on its page, row by row.
  (double, double) origin(int index) {
    final i = index % perPage;
    return (left + (i % columns) * pitchX, top + (i ~/ columns) * pitchY);
  }
}
