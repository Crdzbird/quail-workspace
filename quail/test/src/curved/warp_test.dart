import 'package:quail/quail.dart';
import 'package:quail/src/glyph/polygon_fill.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

const List<QrWarp> _warps = [
  QrCylinderWarp(diameterMm: 60, distanceMm: 250),
  QrCylinderWarp(diameterMm: 80, distanceMm: 150, turnDegrees: 10),
  QrAngledWarp(heightMm: 1600, distanceMm: 3000),
];

void main() {
  setUpAll(useCore);
  late final code = const QrEncoder().encode('https://example.com/curved');

  test('view and print points map back and forth', () {
    for (final w in _warps) {
      for (final (u, v) in [(0.0, 0.0), (12.0, -7.0), (-20.0, 18.0)]) {
        final p = w.toPrint(u, v)!;
        final q = w.toView(p.x, p.y)!;
        expect(q.u, closeTo(u, 1e-9));
        expect(q.v, closeTo(v, 1e-9));
      }
    }
    const can = QrCylinderWarp(diameterMm: 60, distanceMm: 250);
    expect(can.toPrint(40, 0), isNull);
    expect(can.toView(50, 0), isNull);
    const floor = QrAngledWarp(heightMm: 1600, distanceMm: 3000);
    expect(floor.toPrint(0, -2000), isNull);
    expect(floor.toView(0, 9000), isNull);
    expect(floor.elevationDegrees, closeTo(28.07, 0.01));
  });

  test('outlines, raster and dark points agree at every module', () {
    for (final w in _warps) {
      final printed = warpCode(code, w, widthMm: 30);
      final raster = printed.rasterize(8);
      final b = printed.bounds;
      final pitch = 30 / code.size;
      for (var my = 0; my < code.size; my++) {
        for (var mx = 0; mx < code.size; mx++) {
          final dark = code.isDark(mx, my);
          final (u, v) = (mx + 0.5 - code.size / 2, my + 0.5 - code.size / 2);
          final p = w.toPrint(u * pitch, v * pitch)!;
          expect(printed.darkAt(p.x, p.y), dark);
          expect(insidePolygons(printed.outlines, p.x, p.y), dark);
          final px = ((p.x - b.left) * 8).floor();
          final py = ((p.y - b.top) * 8).floor();
          expect(raster.gray[py * raster.width + px], dark ? 0 : 255);
        }
      }
    }
  });

  test('the SVG is in millimetres with one subpath per outline', () {
    final printed = warpCode(code, _warps.first, widthMm: 30);
    final svg = printed.toSvg();
    final b = printed.bounds;
    expect(b.width, greaterThan(30));
    expect(svg, contains('width="${b.width.toStringAsFixed(3)}'));
    expect(svg, contains('fill-rule="evenodd"'));
    expect(
      'M'.allMatches(svg.split(' d="').last),
      hasLength(printed.outlines.length),
    );
    final plain = warpCode(code, _warps.first, widthMm: 30, prewarp: false);
    expect(plain.bounds.width, closeTo(30 * (code.size + 8) / code.size, 1e-9));
    expect(plain.outlines.length, moduleOutlines(code).length);
  });

  test('a code wider than the visible surface is refused', () {
    const thin = QrCylinderWarp(diameterMm: 25, distanceMm: 250);
    expect(() => warpCode(code, thin, widthMm: 30), throwsArgumentError);
    expect(warpCode(code, thin, widthMm: 30, prewarp: false), isNotNull);
  });
}
