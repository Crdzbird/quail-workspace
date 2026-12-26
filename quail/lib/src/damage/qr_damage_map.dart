import 'dart:typed_data';

import 'package:quail/src/api/module_role.dart';
import 'package:quail/src/api/qr_roles.dart';
import 'package:quail/src/damage/codeword_blocks.dart';
import 'package:quail/src/damage/role_weight.dart';
import 'package:quail/src/reference/qr_code.dart';

/// How much each module matters to a code (ADR 0047), 0 to 1: finders
/// and other function patterns by role, data modules by the share of their
/// block's error correction that losing their codeword uses. Place artwork
/// and expect wear where the weights are low.
final class QrDamageMap {
  /// Maps [code].
  factory of(QrCode code) {
    final roles = moduleRoles(code.version);
    final n = code.size;
    final share = 1 / correctableCodewords(code.version, code.ecc);
    final weights = Float32List(n * n);
    final blocks = Int16List(n * n)..fillRange(0, n * n, -1);
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        final role = roles.roleAt(x, y);
        final word = roles.codewordAt(x, y);
        if (role != ModuleRole.data) {
          weights[y * n + x] = roleWeight(role);
          continue;
        }
        if (word < 0) {
          continue;
        }
        blocks[y * n + x] = blockOfCodeword(word, code.version, code.ecc);
        weights[y * n + x] = share > 1 ? 1 : share;
      }
    }
    return QrDamageMap._(n, weights, blocks);
  }

  new _(this.size, this.weights, this.blocks);

  /// Side length in modules.
  final int size;

  /// Weight of every module, row-major.
  final Float32List weights;

  /// Error correction block of every data module, row-major; -1 elsewhere.
  final Int16List blocks;

  /// Weight of the module at column [x], row [y].
  double weightAt(int x, int y) => weights[y * size + x];

  /// Mean weight of the modules in columns [x] to `x + w - 1` and rows [y]
  /// to `y + h - 1`, clipped to the symbol.
  double meanIn(int x, int y, int w, int h) {
    var sum = 0.0;
    var count = 0;
    for (var j = y < 0 ? 0 : y; j < y + h && j < size; j++) {
      for (var i = x < 0 ? 0 : x; i < x + w && i < size; i++) {
        sum += weights[j * size + i];
        count++;
      }
    }
    return count == 0 ? 0 : sum / count;
  }
}
