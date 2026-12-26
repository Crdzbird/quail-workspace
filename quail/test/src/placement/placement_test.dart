import 'dart:math';
import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

FrameView _poster({required bool calmRight}) {
  const w = 800;
  const h = 500;
  final random = Random(7);
  final px = Uint8List(w * h);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final calm = calmRight && x >= 450;
      px[y * w + x] = calm ? 235 - y ~/ 50 : random.nextInt(256);
    }
  }
  return FrameView(pixels: px, width: w, height: h);
}

void main() {
  test('the code goes on the calm, light part', () {
    final p = placeCode(_poster(calmRight: true), modules: 33);
    expect(p.left, greaterThanOrEqualTo(440));
    expect(p.needsPlate, isFalse);
    expect(p.side, greaterThanOrEqualTo(p.minimumSide));
    expect(p.side, greaterThan(0.15 * 500));
    expect(p.left + p.side, lessThanOrEqualTo(800));
  });

  test('a busy picture asks for a plate', () {
    final p = placeCode(_poster(calmRight: false), modules: 33);
    expect(p.needsPlate, isTrue);
    expect(p.busyness, greaterThan(0.1));
  });

  test('a poster and a distance set the smallest size', () {
    final p = placeCode(
      _poster(calmRight: true),
      modules: 33,
      posterWidth: 600,
      distance: 2000,
    );
    final mm = const QrPrintCheck().minimumWidth(33, distance: 2000);
    expect(p.minimumSide, closeTo(mm / 600 * 800, 1e-6));
    expect(p.side, greaterThanOrEqualTo(p.minimumSide - 4));
  });
}
