import 'dart:typed_data';

final (Uint8List, Uint8List) _tables = () {
  final exp = Uint8List(510);
  final log = Uint8List(256);
  var v = 1;
  for (var i = 0; i < 255; i++) {
    exp[i] = v;
    exp[i + 255] = v;
    log[v] = i;
    final doubled = v << 1 ^ (v & 0x80 == 0 ? 0 : 0x11B);
    v = doubled ^ v;
  }
  return (exp, log);
}();

/// The product of [a] and [b] in GF(256) with the AES polynomial 0x11B.
int gfMul(int a, int b) {
  if (a == 0 || b == 0) {
    return 0;
  }
  final (exp, log) = _tables;
  return exp[log[a] + log[b]];
}

/// [a] divided by the nonzero [b] in GF(256).
int gfDiv(int a, int b) {
  if (a == 0) {
    return 0;
  }
  final (exp, log) = _tables;
  return exp[log[a] + 255 - log[b]];
}
