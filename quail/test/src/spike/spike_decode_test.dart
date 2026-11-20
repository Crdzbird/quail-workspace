@TestOn('vm')
library;

import 'dart:typed_data';

import 'package:quail/src/spike/spike_decode.dart';
import 'package:test/test.dart';

import '../../helpers/qr_raster.dart';

void main() {
  group('spikeDecodeGray8', () {
    test('decodes a version 1-M code made by an independent encoder', () {
      final raster = rasterFixture('test/fixtures/spike_v1_m.txt');
      final result = spikeDecodeGray8(
        raster.pixels,
        raster.width,
        raster.height,
      );
      expect(result.status, equals(0));
      expect(result.text, equals('quail m0 spike'));
    });

    test('returns not found on a blank image', () {
      final blank = Uint8List(64 * 64)..fillRange(0, 64 * 64, 255);
      final result = spikeDecodeGray8(blank, 64, 64);
      expect(result.status, equals(3));
      expect(result.text, isNull);
    });

    test('rejects a zero sized image', () {
      final result = spikeDecodeGray8(Uint8List(1), 0, 0);
      expect(result.status, equals(1));
    });
  });
}
