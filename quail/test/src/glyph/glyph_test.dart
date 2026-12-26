import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

void main() {
  setUpAll(useCore);

  test('good glyphs pass, risky ones say why', () {
    expect(QrGlyph.regular(6).check(), isEmpty);
    expect(QrGlyph.star(5).check(), isEmpty);
    expect(QrGlyph.star(4).check(), isEmpty);
    expect(QrGlyph.regular(16, radius: 0.35).check(), [QrGlyphIssue.tooThin]);
    expect(
      QrGlyph.regular(4, radius: 0.75).check(),
      contains(QrGlyphIssue.outsideCell),
    );
    const ring = QrGlyph([
      [(0, 0), (1, 0), (1, 1), (0, 1)],
      [(0.3, 0.3), (0.7, 0.3), (0.7, 0.7), (0.3, 0.7)],
    ]);
    expect(ring.check(), [QrGlyphIssue.openCentre]);
    expect(ring.area, closeTo(0.84, 0.02));
    expect(QrGlyph.star(5), QrGlyph.star(5));
    expect(QrGlyph.star(5), isNot(QrGlyph.star(6)));
  });

  test('the layout keeps finders square and places glyphs', () {
    final code = const QrEncoder().encode('glyph');
    final polys = glyphPolygons(code, QrGlyph.regular(6), quietZone: 2);
    expect(polys.first, [(2.0, 2.0), (9.0, 2.0), (9.0, 9.0), (2.0, 9.0)]);
    expect(polys[1], [(3.0, 3.0), (8.0, 3.0), (8.0, 8.0), (3.0, 8.0)]);
    final svg = glyphSvg(code, QrGlyph.star(5), quietZone: 2);
    expect(svg, startsWith('<svg xmlns="http://www.w3.org/2000/svg"'));
    expect(svg, contains('viewBox="0 0 25 25"'));
    expect(svg, contains('fill-rule="evenodd"'));
  });
}
