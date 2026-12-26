import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';
import '../../helpers/read_raster.dart';

const List<String> _texts = [
  'https://example.com/eco',
  'WIFI:T:WPA;S:quail;P:correct horse battery;;',
  'https://example.com/a/much/longer/path/to/make/a/bigger/symbol?x=1',
];

void main() {
  setUpAll(useCore);

  test('classic squares ink exactly their dark modules', () {
    final code = const QrEncoder().encode(_texts.first);
    final dark = code.modules.where((m) => m == 1).length;
    final ink = inkCoverage(const QrRenderer().geometry(code), code.size);
    expect(ink, closeTo(dark / (code.size * code.size), 1e-9));
  });

  test('the eco look saves ink, stays safe and reads back', () {
    for (final text in _texts) {
      final code = const QrEncoder().encode(text);
      final eco = ecoCode(code, text);
      expect(eco.reads, isTrue, reason: text);
      expect(QrSafeEnvelope(code: code).check(eco.style), isEmpty);
      final geometry = QrRenderer(style: eco.style).geometry(code);
      final report = QrAnalyzer(style: eco.style)
          .analyze(code, geometry: geometry);
      expect(report.score, eco.score);
      expect(eco.score, greaterThanOrEqualTo(60));
      expect(inkCoverage(geometry, code.size), eco.ink);
      expect(eco.saving, greaterThan(0.15), reason: text);
      for (final ppm in [2, 4, 8]) {
        expect(readRaster(geometry.rasterize(ppm)), text, reason: '$ppm');
      }
    }
  });

  test('a stricter margin saves less', () {
    final code = const QrEncoder().encode(_texts.first);
    final loose = ecoCode(code, _texts.first, minScore: 50);
    final strict = ecoCode(code, _texts.first, minScore: 70);
    expect(loose.ink, lessThanOrEqualTo(strict.ink));
    expect(strict.score, greaterThanOrEqualTo(70));
    expect(
      ecoCode(
        code,
        _texts.first,
        shapes: [ModuleShape.square],
      ).style.data.shape,
      ModuleShape.square,
    );
  });
}
