import 'package:quail/src/reference/ecc_level.dart';
import 'package:quail/src/reference/matrix_builder.dart';

bool _bit(int value, int index) => (value >> index) & 1 != 0;

/// The 15-bit masked format word for [ecc] and [mask].
int formatWord(EccLevel ecc, int mask) {
  final data = ecc.formatBits << 3 | mask;
  var rem = data;
  for (var i = 0; i < 10; i++) {
    rem = rem << 1 ^ (rem >> 9) * 0x537;
  }
  return (data << 10 | rem) ^ 0x5412;
}

/// The 18-bit version word for [version].
int versionWord(int version) {
  var rem = version;
  for (var i = 0; i < 12; i++) {
    rem = rem << 1 ^ (rem >> 11) * 0x1F25;
  }
  return version << 12 | rem;
}

/// Draws both copies of the format information and the dark module.
void drawFormat(MatrixBuilder m, EccLevel ecc, int mask) {
  final word = formatWord(ecc, mask);
  for (var i = 0; i <= 5; i++) {
    m.setFunction(8, i, isDark: _bit(word, i));
  }
  m
    ..setFunction(8, 7, isDark: _bit(word, 6))
    ..setFunction(8, 8, isDark: _bit(word, 7))
    ..setFunction(7, 8, isDark: _bit(word, 8));
  for (var i = 9; i < 15; i++) {
    m.setFunction(14 - i, 8, isDark: _bit(word, i));
  }
  for (var i = 0; i < 8; i++) {
    m.setFunction(m.size - 1 - i, 8, isDark: _bit(word, i));
  }
  for (var i = 8; i < 15; i++) {
    m.setFunction(8, m.size - 15 + i, isDark: _bit(word, i));
  }
  m.setFunction(8, m.size - 8, isDark: true);
}

/// Draws both version information blocks (versions 7 and up).
void drawVersion(MatrixBuilder m) {
  if (m.version < 7) {
    return;
  }
  final word = versionWord(m.version);
  for (var i = 0; i < 18; i++) {
    final a = m.size - 11 + i % 3;
    final b = i ~/ 3;
    m
      ..setFunction(a, b, isDark: _bit(word, i))
      ..setFunction(b, a, isDark: _bit(word, i));
  }
}
