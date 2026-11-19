import 'dart:math' as math;

import 'package:quail/src/reference/ecc_level.dart';
import 'package:quail/src/reference/format_info.dart';
import 'package:quail/src/reference/matrix_builder.dart';
import 'package:quail/src/reference/qr_tables.dart';

void _drawFinder(MatrixBuilder m, int cx, int cy) {
  for (var dy = -4; dy <= 4; dy++) {
    for (var dx = -4; dx <= 4; dx++) {
      final x = cx + dx;
      final y = cy + dy;
      if (x < 0 || x >= m.size || y < 0 || y >= m.size) {
        continue;
      }
      final ring = math.max(dx.abs(), dy.abs());
      m.setFunction(x, y, isDark: ring != 2 && ring != 4);
    }
  }
}

void _drawAlignment(MatrixBuilder m, int cx, int cy) {
  for (var dy = -2; dy <= 2; dy++) {
    for (var dx = -2; dx <= 2; dx++) {
      m.setFunction(
        cx + dx,
        cy + dy,
        isDark: math.max(dx.abs(), dy.abs()) != 1,
      );
    }
  }
}

/// Creates a matrix for [version] with every function pattern drawn and the
/// format area reserved.
MatrixBuilder functionPatterns(int version) {
  final m = MatrixBuilder(version);
  for (var i = 0; i < m.size; i++) {
    m
      ..setFunction(6, i, isDark: i.isEven)
      ..setFunction(i, 6, isDark: i.isEven);
  }
  _drawFinder(m, 3, 3);
  _drawFinder(m, m.size - 4, 3);
  _drawFinder(m, 3, m.size - 4);
  final positions = alignmentPositions(version);
  final last = positions.length - 1;
  for (var i = 0; i <= last; i++) {
    for (var j = 0; j <= last; j++) {
      final corner =
          (i == 0 && j == 0) || (i == 0 && j == last) || (i == last && j == 0);
      if (!corner) {
        _drawAlignment(m, positions[i], positions[j]);
      }
    }
  }
  drawFormat(m, EccLevel.low, 0);
  drawVersion(m);
  return m;
}
