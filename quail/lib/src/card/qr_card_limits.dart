import 'package:meta/meta.dart';
import 'package:quail/src/api/module_shape.dart';
import 'package:quail/src/card/qr_card_cell.dart';
import 'package:quail/src/card/qr_card_row.dart';
import 'package:quail/src/card/qr_test_card.dart';

/// What a phone could still read on a test card (ADR 0083). Each limit is
/// the hardest cell of its row read before the first one missed, or null
/// when even the first was missed.
@immutable
final class QrCardLimits {
  /// The limits shown by the payloads a phone [read] from [card].
  factory of(QrTestCard card, Iterable<String> read) {
    final seen = read.toSet();
    QrCardCell? last(QrCardRow row) {
      QrCardCell? best;
      final cells = card.cells.where((c) => c.row == row).toList()
        ..sort((a, b) => a.column - b.column);
      for (final c in cells) {
        if (!seen.contains(c.payload)) {
          return best;
        }
        best = c;
      }
      return best;
    }

    return QrCardLimits._(
      smallestModuleMm: last(QrCardRow.size)?.moduleMm,
      lowestContrast: last(QrCardRow.contrast)?.contrast,
      mostBlurMm: last(QrCardRow.blur)?.blurMm,
      shapes: [
        for (final c in card.cells)
          if (c.row == QrCardRow.shape && seen.contains(c.payload)) c.shape,
      ],
    );
  }

  const new _({
    required this.smallestModuleMm,
    required this.lowestContrast,
    required this.mostBlurMm,
    required this.shapes,
  });

  /// The smallest module read, in millimetres at the stated print size.
  final double? smallestModuleMm;

  /// The lowest ink contrast read, 0 to 1.
  final double? lowestContrast;

  /// The most printed blur read, as a Gaussian spread in millimetres.
  final double? mostBlurMm;

  /// The module shapes read, in the card's order.
  final List<ModuleShape> shapes;
}
