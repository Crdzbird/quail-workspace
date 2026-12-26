import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:quail/src/api/qr_raster.dart';
import 'package:quail/src/nested/nested_files.dart';
import 'package:quail/src/nested/nested_runs.dart';
import 'package:quail/src/reference/qr_code.dart';

/// A small code inside a big one (ADR 0071): the [outer] code at level H
/// with its centre cleared through the logo solver, and the [inner] code,
/// with its own quiet zone, filling the cleared square. Made by
/// `nestCodes`.
@immutable
final class QrNestedCode {
  /// Creates a nested code.
  const factory({
    required QrCode outer,
    required QrCode inner,
    required Uint8List hidden,
    required int box,
    required int innerQuietZone,
  }) = QrNestedCode._;

  const new _({
    required this.outer,
    required this.inner,
    required this.hidden,
    required this.box,
    required this.innerQuietZone,
  });

  /// The big code, read from far away.
  final QrCode outer;

  /// The small code, read up close.
  final QrCode inner;

  /// The outer modules the logo solver cleared, one byte per module.
  final Uint8List hidden;

  /// Side of the cleared square, in outer modules.
  final int box;

  /// Light margin around the inner code, in inner modules.
  final int innerQuietZone;

  /// First outer module of the cleared square, across and down.
  int get boxStart => (outer.size - box) ~/ 2;

  /// Width of an inner module, in outer modules.
  double get innerPitch => box / (inner.size + 2 * innerQuietZone);

  /// Whether the point ([x], [y]), in outer modules from the outer
  /// symbol's top left corner, is dark.
  bool darkAt(double x, double y) {
    final (s, n) = (boxStart, outer.size);
    if (x >= s && y >= s && x < s + box && y < s + box) {
      final ix = ((x - s) / innerPitch).floor() - innerQuietZone;
      final iy = ((y - s) / innerPitch).floor() - innerQuietZone;
      final m = inner.size;
      return ix >= 0 && iy >= 0 && ix < m && iy < m && inner.isDark(ix, iy);
    }
    final (mx, my) = (x.floor(), y.floor());
    return mx >= 0 &&
        my >= 0 &&
        mx < n &&
        my < n &&
        hidden[my * n + mx] == 0 &&
        outer.isDark(mx, my);
  }

  /// The dark parts as rectangles (left, top, width, height) in outer
  /// modules from the outer symbol's top left corner: runs of outer
  /// modules, then runs of inner modules.
  List<(double, double, double, double)> darkRuns() => [
    ...moduleRuns(
      outer.size,
      (x, y) => hidden[y * outer.size + x] == 0 && outer.isDark(x, y),
      0,
      1,
    ),
    ...moduleRuns(
      inner.size,
      inner.isDark,
      boxStart + innerQuietZone * innerPitch,
      innerPitch,
    ),
  ];

  /// The code at [pixelsPerModule] pixels per outer module with a
  /// [quietZone] of outer modules, as 8-bit gray (255 light), two by two
  /// samples a pixel.
  QrRaster rasterize(int pixelsPerModule, {int quietZone = 4}) =>
      nestedRaster(darkAt, outer.size, pixelsPerModule, quietZone);

  /// The code as an SVG document in millimetres, [moduleMm] per outer
  /// module, in the style of `outlineSvg`.
  String toSvg({double moduleMm = 2, int quietZone = 4}) =>
      nestedSvg(darkRuns(), outer.size, moduleMm, quietZone);
}
