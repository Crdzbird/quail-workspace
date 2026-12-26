import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:quail/src/overlay/overlay_patterns.dart';
import 'package:quail/src/overlay/overlay_stack.dart';
import 'package:quail/src/reference/qr_code.dart';

/// A code split into two transparent overlay shares (ADR 0085): each is
/// noise alone, and stacked they show the code. Make one with
/// `overlayCode`.
@immutable
final class QrOverlayCode {
  /// Creates shares from the subpixel masks of each module, row by row.
  const factory({
    required QrCode code,
    required int quietZone,
    required Uint8List first,
    required Uint8List second,
  }) = QrOverlayCode._;

  const new _({
    required this.code,
    required this.quietZone,
    required this.first,
    required this.second,
  });

  /// The code the shares show when stacked.
  final QrCode code;

  /// Modules of noise around the code.
  final int quietZone;

  /// The first share's mask per module (see `overlayPatterns`).
  final Uint8List first;

  /// The second share's mask per module.
  final Uint8List second;

  /// Modules across the noise.
  int get cells => code.size + 2 * quietZone;

  /// Subpixels across a share, noise and border with its marks.
  int get side => 2 * cells + 2 * overlayBorder;

  /// Whether subpixel ([x], [y]) of [share] (1 or 2) is black.
  bool isBlack(int share, int x, int y) {
    final (nx, ny) = (x - overlayBorder, y - overlayBorder);
    if (nx < 0 || ny < 0 || nx >= 2 * cells || ny >= 2 * cells) {
      return overlayMarks(side).any(
        (m) => x >= m.$1 && y >= m.$2 && x < m.$1 + m.$3 && y < m.$2 + m.$4,
      );
    }
    final mask = (share == 1 ? first : second)[(ny >> 1) * cells + (nx >> 1)];
    return (mask >> ((ny & 1) * 2 + (nx & 1))) & 1 == 1;
  }

  /// [share] (1 or 2) at [scale] pixels a subpixel: 0 black, 255 clear,
  /// `width` pixels square.
  ({Uint8List gray, int width}) rasterize(int share, {int scale = 1}) {
    final width = side * scale;
    final gray = Uint8List(width * width);
    for (var y = 0; y < width; y++) {
      for (var x = 0; x < width; x++) {
        gray[y * width + x] = isBlack(share, x ~/ scale, y ~/ scale) ? 0 : 255;
      }
    }
    return (gray: gray, width: width);
  }

  /// The two shares stacked, each pixel the darker of the two, with the
  /// second moved by [dx] and [dy] pixels (bilinear), at [scale] pixels a
  /// subpixel: what a camera sees through both prints.
  ({Uint8List gray, int width}) stack({
    int scale = 1,
    double dx = 0,
    double dy = 0,
  }) {
    final a = rasterize(1, scale: scale);
    final b = rasterize(2, scale: scale);
    return (gray: stackShares(a.gray, b.gray, a.width, dx, dy), width: a.width);
  }
}
