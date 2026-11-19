import 'dart:typed_data';

import 'package:quail/src/reference/ecc_level.dart';

/// An encoded QR code: one byte per module, 1 for dark, row-major.
final class QrSymbol {
  /// Creates a symbol.
  const factory({
    required int version,
    required EccLevel ecc,
    required int mask,
    required Uint8List modules,
  }) = QrSymbol._;

  const new _({
    required this.version,
    required this.ecc,
    required this.mask,
    required this.modules,
  });

  /// Version 1 to 40.
  final int version;

  /// Error correction level actually used (after any boost).
  final EccLevel ecc;

  /// Mask pattern 0 to 7.
  final int mask;

  /// Modules, `size * size` bytes.
  final Uint8List modules;

  /// Side length in modules.
  int get size => version * 4 + 17;
}
