import 'package:meta/meta.dart';
import 'package:quail/src/api/module_shape.dart';
import 'package:quail/src/card/qr_card_row.dart';

/// One code of the phone test card (ADR 0083): its place and how it is
/// printed.
@immutable
final class QrCardCell {
  /// Creates a cell.
  const factory({
    required QrCardRow row,
    required int column,
    required double moduleMm,
    double contrast,
    double blurMm,
    ModuleShape shape,
  }) = QrCardCell._;

  const new _({
    required this.row,
    required this.column,
    required this.moduleMm,
    this.contrast = 1,
    this.blurMm = 0,
    this.shape = ModuleShape.square,
  });

  /// The row.
  final QrCardRow row;

  /// The column, 1 for the easiest code of the row.
  final int column;

  /// Module size in millimetres at the stated print size.
  final double moduleMm;

  /// Ink contrast, 1 for black on white, 0 for no difference.
  final double contrast;

  /// Printed blur: the spread of a Gaussian, in millimetres.
  final double blurMm;

  /// Shape of the data modules.
  final ModuleShape shape;

  /// The cell's name, such as `S3`.
  String get id => '${row.letter}$column';

  /// The payload of the cell's code, which says which cell it is.
  String get payload => 'QUAIL CARD $id';

  /// The caption printed under the code.
  String get label => switch (row) {
    QrCardRow.size => '${moduleMm.toStringAsFixed(2)} mm',
    QrCardRow.contrast => '${(contrast * 100).round()}%',
    QrCardRow.blur => '${blurMm.toStringAsFixed(2)} mm',
    QrCardRow.shape => shape.name,
  };
}
