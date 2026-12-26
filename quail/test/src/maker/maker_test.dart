import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:quail/src/glyph/polygon_fill.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

int diagonalCorners(QrCode code) {
  bool d(int x, int y) =>
      x >= 0 &&
      y >= 0 &&
      x < code.size &&
      y < code.size &&
      code.modules[y * code.size + x] == 1;
  var n = 0;
  for (var y = -1; y < code.size; y++) {
    for (var x = -1; x < code.size; x++) {
      final (a, b, c, e) = (d(x, y), d(x + 1, y), d(x, y + 1), d(x + 1, y + 1));
      n += (a && e && !b && !c) || (b && c && !a && !e) ? 1 : 0;
    }
  }
  return n;
}

void main() {
  setUpAll(useCore);
  late final code = const QrEncoder().encode('https://example.com/maker');
  late final dark = code.modules.where((m) => m == 1).length;

  test('outlines cover exactly the dark modules', () {
    final loops = moduleOutlines(code, quietZone: 0);
    final polys = [
      for (final l in loops) [for (final (x, y) in l) (x * 1.0, y * 1.0)],
    ];
    for (var y = 0; y < code.size; y++) {
      for (var x = 0; x < code.size; x++) {
        expect(
          insidePolygons(polys, x + 0.5, y + 0.5),
          code.modules[y * code.size + x] == 1,
          reason: '$x $y',
        );
      }
    }
    var area = 0;
    for (final l in loops) {
      for (var i = 0; i < l.length; i++) {
        final (a, b) = (l[i], l[(i + 1) % l.length]);
        area += a.$1 * b.$2 - b.$1 * a.$2;
        expect(a.$1 == b.$1 || a.$2 == b.$2, isTrue);
      }
    }
    expect(area ~/ 2, dark);
  });

  test('SVG and DXF carry every loop in millimetres', () {
    final loops = moduleOutlines(code).length;
    final svg = outlineSvg(code, moduleMm: 1.5);
    final side = (code.size + 8) * 1.5;
    expect(svg, contains('width="${side}mm"'));
    expect('M'.allMatches(svg.split(' d="').last), hasLength(loops));
    expect(outlineSvg(code, cut: true), contains('stroke="#ff0000"'));
    final dxf = outlineDxf(code);
    expect(dxf, startsWith('0\nSECTION\n2\nHEADER'));
    expect('POLYLINE'.allMatches(dxf), hasLength(loops));
    expect(dxf, endsWith('0\nEOF\n'));
  });

  test('the STL mesh is closed and holds the right volume', () {
    final mesh = codeMesh(code, moduleMm: 2, baseMm: 2, raiseMm: 1);
    final edges = <(Vertex, Vertex), int>{};
    var volume = 0.0;
    for (final (a, b, c) in mesh) {
      for (final e in [(a, b), (b, c), (c, a)]) {
        edges[e] = (edges[e] ?? 0) + 1;
      }
      volume +=
          (a.$1 * (b.$2 * c.$3 - b.$3 * c.$2) -
              a.$2 * (b.$1 * c.$3 - b.$3 * c.$1) +
              a.$3 * (b.$1 * c.$2 - b.$2 * c.$1)) /
          6;
    }
    var corners = 0;
    for (final MapEntry(key: (a, b), value: n) in edges.entries) {
      expect(edges[(b, a)], n);
      corners += n > 1 ? 1 : 0;
    }
    expect(corners, diagonalCorners(code) * 2);
    final side = code.size + 8;
    expect(volume, closeTo(side * side * 4 * 2 + dark * 4 * 1, 1e-6));
    final stl = codeStl(code);
    expect(stl.length, 84 + 50 * mesh.length);
    expect(ByteData.sublistView(stl).getUint32(80, Endian.little), mesh.length);
  });
}
