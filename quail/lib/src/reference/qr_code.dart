import 'dart:typed_data';

import 'package:quail/src/api/items_key.dart';
import 'package:quail/src/api/keyed_value.dart';
import 'package:quail/src/reference/ecc_level.dart';

/// An encoded QR code: one byte per module, 1 for dark, row-major. A plain
/// value with no native resources; safe to send between isolates.
final class QrCode with KeyedValue {
  /// Creates a symbol.
  const factory({
    required int version,
    required EccLevel ecc,
    required int mask,
    required Uint8List modules,
  }) = QrCode._;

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

  /// Whether the module at column [x], row [y] is dark.
  bool isDark(int x, int y) => modules[y * size + x] != 0;

  @override
  Object get valueKey => (version, ecc, mask, ItemsKey(modules));
}
