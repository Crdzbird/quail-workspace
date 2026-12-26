import 'package:meta/meta.dart';
import 'package:quail/src/reference/qr_code.dart';
import 'package:quail/src/tiling/qr_tiling.dart';
import 'package:quail/src/tiling/tile_decor.dart';

/// A seamless pattern of codes for fabric or wallpaper (ADR 0091): square
/// tiles, each a code of [codes] in a light [quietZone] inside a
/// decorated band [gap] modules wide shared with its neighbours, repeated
/// by [tiling]. Columns of tiles take the codes in turn. Make one with
/// `tilePattern`; units are modules.
@immutable
final class QrTilePattern {
  /// Creates a pattern from codes of one version.
  const factory({
    required List<QrCode> codes,
    QrTiling tiling,
    int quietZone,
    int gap,
    int decor,
  }) = QrTilePattern._;

  const new _({
    required this.codes,
    this.tiling = QrTiling.square,
    this.quietZone = 2,
    this.gap = 4,
    this.decor = 150,
  });

  /// The codes, one per column of tiles in turn, all the same size.
  final List<QrCode> codes;

  /// How the tiles repeat.
  final QrTiling tiling;

  /// The light margin around each code, in modules.
  final int quietZone;

  /// The width of the decorated band between quiet zones, in modules.
  final int gap;

  /// The brightness of the decoration, 0 dark to 255 light.
  final int decor;

  /// The side of one tile: code, quiet zone and half the band each side.
  int get tile => codes.first.size + 2 * quietZone + gap;

  /// The width after which the pattern repeats.
  int get periodWidth => tile * codes.length;

  /// The height after which the pattern repeats.
  int get periodHeight => tiling == QrTiling.square ? tile : 2 * tile;

  /// The tile holding the point ([x], [y]): its column, its row and the
  /// left edge of the tiles in its row.
  ({int column, int row, double left}) tileAt(double x, double y) {
    final row = (y / tile).floor();
    final shift = tiling == QrTiling.brick && row.isOdd ? tile / 2 : 0.0;
    final column = ((x - shift) / tile).floor();
    return (column: column, row: row, left: shift + column * tile);
  }

  /// The brightness at the point ([x], [y]), 0 dark to 255 light.
  int shade(double x, double y) {
    final (:column, :row, :left) = tileAt(x, y);
    final (u, v) = (x - left, y - row * tile.toDouble());
    final code = codes[column % codes.length];
    final start = gap / 2 + quietZone;
    final (cx, cy) = ((u - start).floor(), (v - start).floor());
    final n = code.size;
    if (cx >= 0 && cy >= 0 && cx < n && cy < n) {
      return code.isDark(cx, cy) ? 0 : 255;
    }
    final inner = gap / 2;
    final quiet =
        u >= inner && v >= inner && u <= tile - inner && v <= tile - inner;
    return !quiet && inTileDecor(u, v, tile, gap) ? decor : 255;
  }
}
