import 'dart:typed_data';

import 'package:quail/src/gf/gf256.dart';

int _evalLow(List<int> p, int x) {
  var y = 0;
  for (var j = p.length - 1; j >= 0; j--) {
    y = gfMul(y, x) ^ p[j];
  }
  return y;
}

List<int> _locator(List<int> s) {
  var c = <int>[1];
  var b = <int>[1];
  var (l, m, last) = (0, 1, 1);
  for (var i = 0; i < s.length; i++) {
    var d = s[i];
    for (var j = 1; j <= l && j < c.length; j++) {
      d ^= gfMul(c[j], s[i - j]);
    }
    if (d == 0) {
      m++;
      continue;
    }
    final before = List<int>.of(c);
    final coef = gfMul(d, gfInv(last));
    c = [...c, ...List.filled((b.length + m - c.length).clamp(0, 255), 0)];
    for (var j = 0; j < b.length; j++) {
      c[j + m] ^= gfMul(coef, b[j]);
    }
    if (2 * l <= i) {
      (l, b, last, m) = (i + 1 - l, before, d, 1);
      continue;
    }
    m++;
  }
  return c.sublist(0, l + 1);
}

/// The data of Reed-Solomon codeword [word], whose last [parity] bytes
/// are the error correction of QR's codes (generator roots 2^0 to
/// 2^(parity - 1) in GF(2^8)), with up to parity / 2 wrong bytes
/// corrected, and how many were; null when it cannot be corrected.
(Uint8List, int)? rsCorrect(List<int> word, int parity) {
  final n = word.length;
  final s = [for (var j = 0; j < parity; j++) gfEval(word, gfPow2(j))];
  final out = Uint8List.fromList(word);
  if (s.every((v) => v == 0)) {
    return (Uint8List.sublistView(out, 0, n - parity), 0);
  }
  final lambda = _locator(s);
  final errors = lambda.length - 1;
  final omega = List<int>.filled(parity, 0);
  for (var i = 0; i < parity; i++) {
    for (var j = 0; j < lambda.length && j <= i; j++) {
      omega[i] ^= gfMul(s[i - j], lambda[j]);
    }
  }
  final derivative = [
    for (var j = 1; j < lambda.length; j++) lambda[j] * (j & 1),
  ];
  var found = 0;
  for (var i = 0; i < n; i++) {
    final x = gfPow2(n - 1 - i);
    final xInv = gfInv(x);
    if (_evalLow(lambda, xInv) != 0) {
      continue;
    }
    final den = _evalLow(derivative, xInv);
    if (den == 0) {
      return null;
    }
    out[i] ^= gfMul(gfMul(x, _evalLow(omega, xInv)), gfInv(den));
    found++;
  }
  final clean = found == errors && 2 * errors <= parity;
  return clean &&
          [for (var j = 0; j < parity; j++) gfEval(out, gfPow2(j))]
              .every((v) => v == 0)
      ? (Uint8List.sublistView(out, 0, n - parity), errors)
      : null;
}
