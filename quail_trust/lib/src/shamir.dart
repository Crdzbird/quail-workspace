import 'dart:math';
import 'dart:typed_data';

import 'package:quail_trust/src/gf256.dart';

/// [secret] split by Shamir's scheme over GF(256) (ADR 0084): for each
/// byte a polynomial of degree [threshold] - 1 with the byte as constant
/// and random other coefficients from [random], evaluated at x = 1 to
/// [count]. Entry i holds the values at x = i + 1.
List<Uint8List> shamirSplit(
  List<int> secret,
  int threshold,
  int count,
  Random random,
) {
  final shares = [for (var i = 0; i < count; i++) Uint8List(secret.length)];
  for (final (at, byte) in secret.indexed) {
    final coefficients = [
      byte,
      for (var i = 1; i < threshold; i++) random.nextInt(256),
    ];
    for (var x = 1; x <= count; x++) {
      var y = 0;
      for (final c in coefficients.reversed) {
        y = gfMul(y, x) ^ c;
      }
      shares[x - 1][at] = y;
    }
  }
  return shares;
}

/// The constant terms behind [points], pairs of distinct nonzero x and
/// equally long value lists: Lagrange interpolation at x = 0 in GF(256).
Uint8List shamirCombine(List<(int, List<int>)> points) {
  final length = points.first.$2.length;
  final out = Uint8List(length);
  for (final (i, (xi, yi)) in points.indexed) {
    var weight = 1;
    for (final (j, (xj, _)) in points.indexed) {
      weight = i == j ? weight : gfMul(weight, gfDiv(xj, xj ^ xi));
    }
    for (var at = 0; at < length; at++) {
      out[at] ^= gfMul(yi[at], weight);
    }
  }
  return out;
}
