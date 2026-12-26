import 'dart:math';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

const List<String> _texts = [
  'https://example.com/tile/1',
  'https://example.com/tile/2',
  'https://example.com/tile/3',
];

void main() {
  setUpAll(useCore);

  for (final tiling in QrTiling.values) {
    test('the ${tiling.name} pattern repeats without a seam', () {
      final p = tilePattern(_texts, tiling: tiling);
      expect(p.codes.map((c) => c.version).toSet(), {2});
      expect(p.tile, 25 + 4 + 4);
      expect(p.periodWidth, 99);
      expect(p.periodHeight, tiling == QrTiling.square ? 33 : 66);
      final random = Random(9);
      for (var i = 0; i < 2000; i++) {
        final x = random.nextDouble() * 400 - 200;
        final y = random.nextDouble() * 400 - 200;
        final v = p.shade(x, y);
        expect(p.shade(x + p.periodWidth, y), v);
        expect(p.shade(x, y - p.periodHeight), v);
      }
    });

    test('every ${tiling.name} tile reads, each column its own code', () {
      final p = tilePattern(_texts, tiling: tiling);
      final r = tileRaster(p, width: 99 * 3, height: 33 * 3, scale: 3);
      final read = decodeFrame(
        FrameView(pixels: r.gray, width: r.width, height: r.height),
        pipeline: QrReadPipeline.stillImage,
      ).results.where((r) => r.isValid).map((r) => r.text).toSet();
      expect(read, _texts.toSet());
      final svg = tileSvg(p, repeatsAcross: 3);
      expect(svg, contains('<pattern id="quail-tiles" width="99" '));
      expect(svg, contains('viewBox="0 0 297 ${p.periodHeight * 2}"'));
      final tiles = (p.periodHeight ~/ 33 + 2) * 5;
      const dots = (25 + 4 - 1) ~/ 2 + 1;
      expect('<circle '.allMatches(svg), hasLength(tiles * dots * 4));
    });
  }

  test('a pattern needs a payload', () {
    expect(() => tilePattern([]), throwsArgumentError);
  });
}
