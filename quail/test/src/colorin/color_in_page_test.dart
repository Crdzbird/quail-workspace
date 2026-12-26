import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';
import '../../helpers/hand_coloring.dart';

void main() {
  setUpAll(useCore);
  late final code = const QrEncoder().encode('https://example.com/colour-in');
  late final dark = code.modules.where((m) => m == 1).length;

  test('the page marks every dark cell but the printed finders', () {
    final page = QrColorInPage(code: code);
    expect(code.version, 3);
    expect(page.toColor, dark - 3 * 33);
    expect(QrColorInPage(code: code, prefillFinders: false).toColor, dark);
    final svg = colorInSvg(page);
    expect(svg, contains('width="296mm"'));
    expect('<circle '.allMatches(svg), hasLength(page.toColor));
    expect('h8v8h-8z'.allMatches(svg), hasLength(3 * 33));
    final r = colorInRaster(page);
    expect(r.width, 370);
    expect(r.gray[45 * 370 + 45], 0);
    expect(r.gray[5 * 370 + 5], 255);
    expect(r.gray[(4 * 10 + 15) * 370 + 4 * 10 + 15], 255);
  });

  test('a blank page is found, does not read, and lists every cell', () {
    final page = QrColorInPage(code: code);
    final all = {
      for (var y = 0; y < page.size; y++)
        for (var x = 0; x < page.size; x++)
          if (page.marked(x, y)) (x, y),
    };
    final check = checkColoring(handColor(page, skip: all), page);
    expect(check.reads, isFalse);
    expect(check.located, isTrue);
    expect(check.missed, all.toList());
    expect(check.stray, isEmpty);
    expect(check.done, isFalse);
  });

  test('without printed finders a blank page is not found', () {
    final page = QrColorInPage(code: code, prefillFinders: false);
    final all = {
      for (var y = 0; y < page.size; y++)
        for (var x = 0; x < page.size; x++) (x, y),
    };
    final blank = checkColoring(handColor(page, skip: all), page);
    expect(blank.located, isFalse);
    expect(blank.diagnosis?.top?.problem, QrProblem.notFound);
    final coloured = checkColoring(handColor(page, cover: 0.6), page);
    expect(coloured.done, isTrue);
    expect(coloured.text, 'https://example.com/colour-in');
  });
}
