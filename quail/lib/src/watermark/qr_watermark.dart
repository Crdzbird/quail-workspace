import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:quail/src/glyph/glyph_layout.dart';
import 'package:quail/src/reference/qr_code.dart';

/// A code with a hidden watermark in the shapes of its dark data modules
/// (ADR 0078): each carries a pair of corner notches, top left and bottom
/// right ([notches] 1) or top right and bottom left (2), [notch] of a
/// module wide; 0 marks a plain square. Module centres, where scanners
/// look, are untouched. Make one with `watermarkCode`.
@immutable
final class QrWatermark {
  /// Creates a watermarked code.
  const factory({
    required QrCode code,
    required Uint8List notches,
    required double notch,
  }) = QrWatermark._;

  const new _({required this.code, required this.notches, required this.notch});

  /// The code.
  final QrCode code;

  /// Per module, row by row: 0 square, 1 notched top left and bottom
  /// right, 2 notched top right and bottom left; light modules ignore it.
  final Uint8List notches;

  /// Notch side in modules.
  final double notch;

  /// The dark parts as polygons in modules with a [quietZone] margin.
  List<GlyphPolygon> polygons({int quietZone = 4}) {
    final n = code.size;
    final s = notch;
    final out = <GlyphPolygon>[];
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (!code.isDark(x, y)) {
          continue;
        }
        final (l, t) = ((x + quietZone) * 1.0, (y + quietZone) * 1.0);
        final (r, b) = (l + 1, t + 1);
        final p = [(l + s, t), (r, t), (r, b - s), (r - s, b - s)];
        final cut = [...p, for (final (u, v) in p) (l + r - u, t + b - v)];
        out.add(switch (notches[y * n + x]) {
          1 => cut,
          2 => [for (final (u, v) in cut) (l + r - u, v)],
          _ => [(l, t), (r, t), (r, b), (l, b)],
        });
      }
    }
    return out;
  }

  /// [scale] pixels per module with a [quietZone] of modules, as 8-bit
  /// grey (255 light), `width` pixels square; notches are rounded to
  /// whole pixels, at least one.
  ({Uint8List gray, int width}) rasterize(int scale, {int quietZone = 4}) {
    final n = code.size;
    final width = (n + 2 * quietZone) * scale;
    final px = Uint8List(width * width)..fillRange(0, width * width, 255);
    final cut = (notch * scale).round().clamp(1, scale ~/ 2);
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        final kind = notches[y * n + x];
        for (var j = 0; j < scale && code.isDark(x, y); j++) {
          for (var i = 0; i < scale; i++) {
            final (top, left) = (j < cut, i < cut);
            final (bottom, right) = (j >= scale - cut, i >= scale - cut);
            final hole =
                (kind == 1 && ((top && left) || (bottom && right))) ||
                (kind == 2 && ((top && right) || (bottom && left)));
            final at = ((y + quietZone) * scale + j) * width;
            px[at + (x + quietZone) * scale + i] = hole ? 255 : 0;
          }
        }
      }
    }
    return (gray: px, width: width);
  }
}
