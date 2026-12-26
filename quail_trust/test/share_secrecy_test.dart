import 'dart:math';

import 'package:quail_trust/src/gf256.dart';
import 'package:quail_trust/src/shamir.dart';
import 'package:test/test.dart';

const int _runs = 20000;

List<int> _cells(List<int> secret, int seed, List<int> shown) {
  final random = Random(seed);
  final cells = List.filled(256, 0);
  for (var run = 0; run < _runs; run++) {
    final shares = shamirSplit(secret, 3, 5, random);
    cells[(shares[shown[0]][0] >> 4) * 16 + (shares[shown[1]][0] >> 4)]++;
  }
  return cells;
}

double _uniform(List<int> cells) {
  final e = _runs / cells.length;
  return cells.fold(0, (sum, c) => sum + (c - e) * (c - e) / e);
}

double _same(List<int> a, List<int> b) {
  var sum = 0.0;
  for (var i = 0; i < a.length; i++) {
    final e = (a[i] + b[i]) / 2;
    sum += 2 * (a[i] - e) * (a[i] - e) / e;
  }
  return sum;
}

void main() {
  test('two shares of a 3 of 5 split fit every secret equally often', () {
    for (final secret in [0x00, 0x41, 0xFF]) {
      final seen = List.filled(65536, 0);
      for (var a1 = 0; a1 < 256; a1++) {
        for (var a2 = 0; a2 < 256; a2++) {
          int y(int x) => secret ^ gfMul(a1, x) ^ gfMul(a2, gfMul(x, x));
          seen[y(1) << 8 | y(2)]++;
        }
      }
      expect(seen.every((n) => n == 1), isTrue);
    }
  });

  test('two shares look the same whatever the secret', () {
    final stats = <double>[];
    for (final shown in [
      [0, 1],
      [2, 4],
    ]) {
      final zero = _cells([0x00], 7, shown);
      final full = _cells([0xFF], 8, shown);
      stats.addAll([_uniform(zero), _uniform(full), _same(zero, full)]);
    }
    expect(stats.every((s) => s < 360), isTrue, reason: '$stats');
    expect(stats.every((s) => s > 160), isTrue, reason: '$stats');
  });

  test('three shares do tell the secret', () {
    final shares = shamirSplit([0x00, 0xFF, 0x41], 3, 5, Random(3));
    expect(shamirCombine([(1, shares[0]), (3, shares[2]), (5, shares[4])]), [
      0x00,
      0xFF,
      0x41,
    ]);
    expect(
      shamirCombine([(1, shares[0]), (3, shares[2])]),
      isNot([0x00, 0xFF, 0x41]),
    );
  });
}
