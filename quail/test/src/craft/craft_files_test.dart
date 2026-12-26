import 'dart:convert';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

const String _text = 'https://example.com/craft';

bool _cell(QrCode code, int x, int y, int q) =>
    x >= q &&
    y >= q &&
    x < code.size + q &&
    y < code.size + q &&
    code.isDark(x - q, y - q);

void main() {
  setUpAll(useCore);
  late final code = const QrEncoder().encode(_text);
  late final dark = code.modules.where((m) => m == 1).length;

  test('plates cover every stud once, in their colour', () {
    final plan = brickPlan(code);
    expect(plan.side, 29);
    expect(plan.sideMm, 232);
    final hits = List<int>.filled(29 * 29, 0);
    for (final p in plan.parts) {
      expect(
        brickPlates,
        contains(
          p.width < p.height ? (p.width, p.height) : (p.height, p.width),
        ),
      );
      for (var y = p.y; y < p.y + p.height; y++) {
        for (var x = p.x; x < p.x + p.width; x++) {
          hits[y * 29 + x]++;
          expect(p.dark, _cell(code, x, y, 2));
        }
      }
    }
    expect(hits.every((h) => h == 1), isTrue);
    expect(plan.parts.length, 274);
    final list = plan.partsList;
    expect(list.fold(0, (n, p) => n + p.count), plan.parts.length);
    expect(list.first, (dark: true, size: '1x8', count: 1));
    final csv = brickCsv(plan).split('\n');
    expect(csv.first, 'colour,size,count');
    expect(csv.last, 'baseplate,29x29,1');
    expect(csv, hasLength(list.length + 2));
    final svg = brickSvg(plan);
    expect(svg, contains('width="232mm"'));
    expect('<rect '.allMatches(svg), hasLength(plan.parts.length + 1));
    expect('<circle '.allMatches(svg), hasLength(29 * 29));
  });

  test('the stitch chart counts stitches, thread and size', () {
    final chart = stitchChart(code);
    expect(chart.side, 33);
    expect(chart.stitches, dark);
    expect(chart.sideMm, closeTo(33 / 14 * 25.4, 1e-9));
    expect(
      chart.threadMetres,
      closeTo(dark * 25.4 / 14 * 4.828427 / 1000, 1e-6),
    );
    expect(chart.skeins, 1);
    final big = stitchChart(code, fabricCount: 11, strands: 6);
    expect(big.sideMm, closeTo(33 / 11 * 25.4, 1e-9));
    expect(big.skeins, (big.threadMetres * 6 / 48).ceil());
    final svg = stitchSvg(chart);
    expect('l0.6 0.6'.allMatches(svg), hasLength(dark));
    expect('l-0.6 0.6'.allMatches(svg), hasLength(dark));
    expect(svg, contains('$dark full stitches'));
    expect(svg, contains('14-count fabric, 6.0 by 6.0 cm'));
  });

  test('the block grid holds the code in CSV and JSON', () {
    final rows = blockCsv(code, light: 'snow').split('\n');
    final json = jsonDecode(blockJson(code)) as Map<String, Object?>;
    expect(json['width'], 29);
    expect(json['palette'], ['white', 'black']);
    final digits = (json['rows']! as List).cast<String>();
    for (var y = 0; y < 29; y++) {
      final names = rows[y].split(',');
      for (var x = 0; x < 29; x++) {
        final d = _cell(code, x, y, 2);
        expect(names[x], d ? 'black' : 'snow');
        expect(digits[y][x], d ? '1' : '0');
      }
    }
  });
}
