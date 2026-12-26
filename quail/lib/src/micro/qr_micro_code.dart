import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:quail/src/reference/ecc_level.dart';

/// An encoded Micro QR symbol (ADR 0063): one byte per module, 1 dark,
/// row-major, [size] modules square (11 to 17). Use a quiet zone of 2.
@immutable
final class QrMicroCode {
  /// Creates a symbol.
  const factory({
    required int version,
    required EccLevel ecc,
    required int mask,
    required Uint8List modules,
  }) = QrMicroCode._;

  const new _({
    required this.version,
    required this.ecc,
    required this.mask,
    required this.modules,
  });

  /// Version M1 to M4, as 1 to 4.
  final int version;

  /// Error correction level; M1 only detects errors.
  final EccLevel ecc;

  /// Mask 0 to 3.
  final int mask;

  /// Modules, `size * size` bytes.
  final Uint8List modules;

  /// Side in modules.
  int get size => 2 * version + 9;

  /// [quietZone] modules of light around the symbol, [scale] pixels per
  /// module, as 8-bit gray (255 light), for previews and tests.
  ({Uint8List gray, int side}) rasterize(int scale, {int quietZone = 2}) {
    final side = (size + 2 * quietZone) * scale;
    final gray = Uint8List(side * side)..fillRange(0, side * side, 255);
    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        if (modules[y * size + x] == 0) {
          continue;
        }
        for (var j = 0; j < scale; j++) {
          final row = ((y + quietZone) * scale + j) * side;
          gray.fillRange(
            row + (x + quietZone) * scale,
            row + (x + quietZone + 1) * scale,
            0,
          );
        }
      }
    }
    return (gray: gray, side: side);
  }
}
