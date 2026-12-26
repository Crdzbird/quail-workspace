import 'dart:typed_data';

bool _maskBit(int mask, int x, int y) => switch (mask) {
  0 => y.isEven,
  1 => (y ~/ 2 + x ~/ 3).isEven,
  2 => (y * x) % 6 < 3,
  _ => (y + x + (y * x) % 3).isEven,
};

/// The function modules of an [n] module Micro QR symbol and their colours:
/// the finder and separator, the timing patterns on row and column 0, and
/// the format area, which [placeFormat] fills.
(Uint8List dark, Uint8List function) microFunction(int n) {
  final dark = Uint8List(n * n);
  final function = Uint8List(n * n);
  for (var y = 0; y < 9; y++) {
    for (var x = 0; x < 9; x++) {
      function[y * n + x] = 1;
      final d = [(x - 3).abs(), (y - 3).abs()].reduce((a, b) => a > b ? a : b);
      dark[y * n + x] = x < 7 && y < 7 && d != 2 ? 1 : 0;
    }
  }
  for (var i = 8; i < n; i++) {
    function[i] = 1;
    function[i * n] = 1;
    dark[i] = i.isEven ? 1 : 0;
    dark[i * n] = i.isEven ? 1 : 0;
  }
  return (dark, function);
}

/// Writes [bits] into the free modules of [dark] in the order zxing-cpp
/// and ISO/IEC 18004 read them: column pairs from the right, alternately
/// up and down, XORed with Micro QR [mask] (0 to 3).
void placeMicro(
  Uint8List dark,
  Uint8List function,
  int n,
  List<bool> bits,
  int mask,
) {
  var i = 0;
  var up = true;
  for (var x = n - 1; x > 0; x -= 2) {
    for (var row = 0; row < n; row++) {
      final y = up ? n - 1 - row : row;
      for (var col = 0; col < 2; col++) {
        final xx = x - col;
        if (function[y * n + xx] == 0) {
          final bit = i < bits.length && bits[i];
          dark[y * n + xx] = bit != _maskBit(mask, xx, y) ? 1 : 0;
          i++;
        }
      }
    }
    up = !up;
  }
}

/// Writes the 15 format bits of symbol [number] and [mask]: BCH(15, 5)
/// with generator 0x537, XORed with 0x4445, along row 8 then up column 8.
void placeFormat(Uint8List dark, int n, int number, int mask) {
  final data = number << 2 | mask;
  var v = data << 10;
  for (var b = 14; b >= 10; b--) {
    if ((v >> b) & 1 == 1) {
      v ^= 0x537 << (b - 10);
    }
  }
  final bits = (data << 10 | v) ^ 0x4445;
  for (var x = 1; x <= 8; x++) {
    dark[8 * n + x] = (bits >> (15 - x)) & 1;
  }
  for (var y = 7; y >= 1; y--) {
    dark[y * n + 8] = (bits >> (y - 1)) & 1;
  }
}

/// The mask score of ISO/IEC 18004 for Micro QR: dark modules on the right
/// and bottom edges, the smaller times 16 plus the larger; higher is
/// better.
int microMaskScore(Uint8List dark, int n) {
  var right = 0;
  var bottom = 0;
  for (var i = 1; i < n; i++) {
    right += dark[i * n + n - 1];
    bottom += dark[(n - 1) * n + i];
  }
  return right <= bottom ? right * 16 + bottom : bottom * 16 + right;
}
