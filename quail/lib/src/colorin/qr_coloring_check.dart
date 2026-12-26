import 'package:meta/meta.dart';
import 'package:quail/src/doctor/qr_diagnosis.dart';

/// What `checkColoring` made of a photo of a coloured page (ADR 0081):
/// whether it reads, and which cells are wrong, as (column, row) of the
/// symbol.
@immutable
final class QrColoringCheck {
  /// Creates a check.
  const factory({
    required bool reads,
    required String? text,
    required bool located,
    required List<(int, int)> missed,
    required List<(int, int)> stray,
    QrDiagnosis? diagnosis,
  }) = QrColoringCheck._;

  const new _({
    required this.reads,
    required this.text,
    required this.located,
    required this.missed,
    required this.stray,
    this.diagnosis,
  });

  /// Whether quail's reader reads the page as the code it was made from.
  final bool reads;

  /// The text read, or null when nothing decoded.
  final String? text;

  /// Whether the symbol was found, so its cells could be checked.
  final bool located;

  /// Cells marked for colouring that look uncoloured, row by row.
  final List<(int, int)> missed;

  /// Cells that should stay light but look coloured, row by row.
  final List<(int, int)> stray;

  /// The scan doctor's findings when the page does not read and no cell
  /// is to blame, or the symbol was not found: they point at the photo
  /// (too small, dim, blurry) rather than the colouring.
  final QrDiagnosis? diagnosis;

  /// Every wrong cell: missed, then stray.
  List<(int, int)> get wrong => [...missed, ...stray];

  /// Whether the page reads and no cell is wrong.
  bool get done => reads && wrong.isEmpty;
}
