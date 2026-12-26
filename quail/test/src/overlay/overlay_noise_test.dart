import 'dart:math';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

bool _dark(QrOverlayCode o, int i) {
  final (x, y) = (i % o.cells - o.quietZone, i ~/ o.cells - o.quietZone);
  final c = o.code;
  return x >= 0 && y >= 0 && x < c.size && y < c.size && c.isDark(x, y);
}

double _chi(List<List<int>> t) {
  final rows = [for (final r in t) r[0] + r[1]];
  final cols = [t[0][0] + t[1][0], t[0][1] + t[1][1]];
  final n = rows[0] + rows[1];
  var sum = 0.0;
  for (var i = 0; i < 2; i++) {
    for (var j = 0; j < 2; j++) {
      final e = rows[i] * cols[j] / n;
      sum += (t[i][j] - e) * (t[i][j] - e) / e;
    }
  }
  return sum;
}

void main() {
  setUpAll(useCore);
  late final code = const QrEncoder().encode('https://example.com/o/52');

  test('each share alone is uniform noise, whatever the module', () {
    for (final share in [1, 2]) {
      final table = [
        [0, 0],
        [0, 0],
      ];
      for (var seed = 0; seed < 20; seed++) {
        final o = overlayCode(code, random: Random(seed));
        final masks = share == 1 ? o.first : o.second;
        for (var i = 0; i < masks.length; i++) {
          table[_dark(o, i) ? 1 : 0][masks[i] == 9 ? 1 : 0]++;
        }
      }
      final n = table.expand((r) => r).reduce((a, b) => a + b);
      final nines = table[0][1] + table[1][1];
      expect((nines / n - 0.5).abs(), lessThan(0.01));
      expect(_chi(table), lessThan(6.63), reason: '$table');
    }
  });

  test('the two shares agree on light modules and differ on dark', () {
    final o = overlayCode(code, random: Random(9));
    for (var i = 0; i < o.first.length; i++) {
      expect(o.first[i] == o.second[i], !_dark(o, i));
    }
  });
}
