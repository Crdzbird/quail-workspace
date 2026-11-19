import 'package:quail/src/reference/matrix_builder.dart';

/// Whether mask [mask] inverts column [x], row [y] (ISO/IEC 18004 Table 10).
bool maskInverts(int mask, int x, int y) => switch (mask) {
  0 => (x + y).isEven,
  1 => y.isEven,
  2 => x % 3 == 0,
  3 => (x + y) % 3 == 0,
  4 => (x ~/ 3 + y ~/ 2).isEven,
  5 => (x * y) % 2 + (x * y) % 3 == 0,
  6 => ((x * y) % 2 + (x * y) % 3).isEven,
  _ => ((x + y) % 2 + (x * y) % 3).isEven,
};

/// Places [codewords] in the zigzag order, most significant bit first.
void placeCodewords(MatrixBuilder m, List<int> codewords) {
  final total = codewords.length * 8;
  var bit = 0;
  for (var right = m.size - 1; right >= 1; right -= 2) {
    final column = right == 6 ? 5 : right;
    right = column;
    final upward = (column + 1) & 2 == 0;
    for (var step = 0; step < m.size; step++) {
      final y = upward ? m.size - 1 - step : step;
      for (var j = 0; j < 2; j++) {
        final x = column - j;
        if (m.isFunction(x, y) || bit >= total) {
          continue;
        }
        m.set(x, y, isDark: (codewords[bit >> 3] >> (7 - (bit & 7))) & 1 != 0);
        bit++;
      }
    }
  }
}

/// XORs every non-function module with mask [mask].
void applyMask(MatrixBuilder m, int mask) {
  for (var y = 0; y < m.size; y++) {
    for (var x = 0; x < m.size; x++) {
      if (!m.isFunction(x, y) && maskInverts(mask, x, y)) {
        m.flip(x, y);
      }
    }
  }
}
