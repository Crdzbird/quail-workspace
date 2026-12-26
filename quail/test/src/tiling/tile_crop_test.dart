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
    for (final payloads in [_texts.take(1).toList(), _texts]) {
      final name = '${tiling.name}, ${payloads.length} payload(s)';
      test('$name: any crop 2.5 tiles across reads a code', () {
        final p = tilePattern(payloads, tiling: tiling);
        final side = (2.5 * p.tile).round() * 3;
        final random = Random(payloads.length + 10 * tiling.index);
        for (var i = 0; i < 25; i++) {
          final crop = tileRaster(
            p,
            width: side,
            height: side,
            scale: 3,
            angle: random.nextDouble() * 2 * pi,
            originX: random.nextDouble() * p.periodWidth,
            originY: random.nextDouble() * p.periodHeight,
          );
          final read = decodeFrame(
            FrameView(pixels: crop.gray, width: side, height: side),
          ).results.where((r) => r.isValid && payloads.contains(r.text));
          expect(read, isNotEmpty, reason: 'crop $i');
        }
      });
    }
  }
}
