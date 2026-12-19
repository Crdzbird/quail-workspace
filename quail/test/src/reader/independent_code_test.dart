@TestOn('vm')
library;

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/qr_raster.dart';

void main() {
  test('decodes a version 1-M code made by an independent encoder', () {
    final raster = rasterFixture('test/fixtures/nayuki_v1_m.txt');
    final scan = decodeFrame(
      FrameView(
        pixels: raster.pixels,
        width: raster.width,
        height: raster.height,
      ),
    );
    expect(scan.results.single.text, equals('quail m0 spike'));
  });
}
