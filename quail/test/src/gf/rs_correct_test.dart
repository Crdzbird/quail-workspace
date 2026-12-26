import 'dart:math';

import 'package:quail/src/gf/gf256.dart';
import 'package:quail/src/gf/rs_correct.dart';
import 'package:quail/src/reference/reed_solomon.dart';
import 'package:test/test.dart';

void main() {
  test('the field matches the reference encoder', () {
    for (final (a, b) in [(3, 7), (0x53, 0xCA), (255, 255), (0, 9)]) {
      expect(gfMul(a, b), gfMultiply(a, b));
    }
    expect(gfMul(0x53, gfInv(0x53)), 1);
  });

  test('up to parity / 2 wrong bytes are corrected', () {
    final random = Random(7);
    for (var trial = 0; trial < 50; trial++) {
      final data = [for (var i = 0; i < 40; i++) random.nextInt(256)];
      final word = [...data, ...remainder(data, generatorPolynomial(16))];
      final errors = trial % 10;
      final wrong = List.of(word);
      final places = <int>{};
      while (places.length < errors) {
        places.add(random.nextInt(word.length));
      }
      for (final p in places) {
        wrong[p] ^= 1 + random.nextInt(255);
      }
      final fixed = rsCorrect(wrong, 16);
      if (errors <= 8) {
        expect(fixed!.$1, data, reason: '$errors errors');
        expect(fixed.$2, errors);
        continue;
      }
      expect(fixed == null || fixed.$1.toString() != data.toString(), isTrue);
    }
  });
}
