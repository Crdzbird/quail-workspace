import 'package:meta/meta.dart';
import 'package:quail/src/grading/ideal_pattern.dart';
import 'package:quail/src/reference/qr_code.dart';

/// A colouring page of [code] (ADR 0081): a light grid over the symbol
/// with a dot in each cell to colour, and, with [prefillFinders], the
/// three finder patterns printed solid, so a scanner finds the page
/// before it is done. Coloured in, it is the working code.
@immutable
final class QrColorInPage {
  /// Creates a page.
  const factory({required QrCode code, int quietZone, bool prefillFinders}) =
      QrColorInPage._;

  const new _({
    required this.code,
    this.quietZone = 4,
    this.prefillFinders = true,
  });

  /// The code the page becomes.
  final QrCode code;

  /// The blank border around the grid, in cells.
  final int quietZone;

  /// Whether the finder patterns come printed.
  final bool prefillFinders;

  /// Side of the symbol in cells.
  int get size => code.size;

  /// Whether the module at column [x], row [y] is part of a finder
  /// pattern or its light separator.
  bool inFinder(int x, int y) {
    final n = code.size;
    bool near(int ox, int oy) =>
        x >= ox - 1 && x <= ox + 7 && y >= oy - 1 && y <= oy + 7;
    return idealPattern(x, y, n) != null &&
        (near(0, 0) || near(n - 7, 0) || near(0, n - 7));
  }

  /// Whether the cell at column [x], row [y] comes printed dark.
  bool prefilled(int x, int y) =>
      prefillFinders && inFinder(x, y) && code.isDark(x, y);

  /// Whether the cell at column [x], row [y] is marked for colouring.
  bool marked(int x, int y) => code.isDark(x, y) && !prefilled(x, y);

  /// How many cells are marked for colouring.
  int get toColor {
    var count = 0;
    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        count += marked(x, y) ? 1 : 0;
      }
    }
    return count;
  }
}
