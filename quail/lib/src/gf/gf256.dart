import 'dart:typed_data';

final Uint8List _exp = () {
  final t = Uint8List(512);
  var x = 1;
  for (var i = 0; i < 255; i++) {
    t[i] = x;
    x = (x << 1) ^ ((x & 0x80) != 0 ? 0x11D : 0);
  }
  for (var i = 255; i < 512; i++) {
    t[i] = t[i - 255];
  }
  return t;
}();

final Uint8List _log = () {
  final t = Uint8List(256);
  for (var i = 0; i < 255; i++) {
    t[_exp[i]] = i;
  }
  return t;
}();

/// 2 raised to [n] in GF(2^8) with the field polynomial 0x11D, the field
/// of QR's Reed-Solomon codes.
int gfPow2(int n) => _exp[n % 255];

/// [a] times [b] in GF(2^8).
int gfMul(int a, int b) => a == 0 || b == 0 ? 0 : _exp[_log[a] + _log[b]];

/// The inverse of [a], not 0, in GF(2^8).
int gfInv(int a) => _exp[255 - _log[a]];

/// The value at [x] of the polynomial with [coefficients], highest power
/// first.
int gfEval(List<int> coefficients, int x) {
  var y = 0;
  for (final c in coefficients) {
    y = gfMul(y, x) ^ c;
  }
  return y;
}
