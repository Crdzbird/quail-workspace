import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:quail/src/layers/layer_color.dart';
import 'package:quail/src/reference/qr_code.dart';

/// Three codes of the same version in one symbol (ADR 0077): [codes]
/// first in luma, which any scanner reads, then two in chroma, which
/// quail's `readColorLayers` reads. Make one with `colorLayers`.
@immutable
final class QrColorLayers {
  /// Creates layers from three codes of one version.
  const factory(List<QrCode> codes) = QrColorLayers._;

  const new _(this.codes);

  /// The luma code, then the blue and the red chroma codes.
  final List<QrCode> codes;

  /// Side length in modules.
  int get size => codes.first.size;

  /// The colour of the module at column [x], row [y], as 0xFFRRGGBB.
  int colorAt(int x, int y) => layerColor(
    first: codes[0].isDark(x, y),
    second: codes[1].isDark(x, y),
    third: codes[2].isDark(x, y),
  );

  /// [scale] pixels per module with a white [quietZone] of modules, as
  /// RGBA bytes, `width` pixels square.
  ({Uint8List rgba, int width}) rasterize(int scale, {int quietZone = 4}) {
    final width = (size + 2 * quietZone) * scale;
    final rgba = Uint8List(width * width * 4)
      ..fillRange(0, width * width * 4, 255);
    for (var py = 0; py < width; py++) {
      final my = py ~/ scale - quietZone;
      for (var px = 0; px < width; px++) {
        final mx = px ~/ scale - quietZone;
        if (mx < 0 || my < 0 || mx >= size || my >= size) {
          continue;
        }
        final c = colorAt(mx, my);
        final at = (py * width + px) * 4;
        rgba
          ..[at] = c >> 16 & 0xFF
          ..[at + 1] = c >> 8 & 0xFF
          ..[at + 2] = c & 0xFF;
      }
    }
    return (rgba: rgba, width: width);
  }
}
