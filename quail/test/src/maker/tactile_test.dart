import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:quail/src/maker/dome_mesh.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';
import '../../helpers/mesh_checks.dart';

const String _text = 'https://example.com/menu';

const double _apex = 2 + BrailleSize.dotHeight;

List<int> _readBraille(List<Triangle> mesh, int count) {
  const p = BrailleSize.dotSpacing;
  final apexes = {
    for (final t in mesh)
      for (final v in [t.$1, t.$2, t.$3])
        if (v.$3 == _apex) (v.$1, v.$2),
  };
  final top = apexes.map((a) => a.$2).reduce((a, b) => a > b ? a : b);
  final mark = [
    for (final t in mesh)
      for (final v in [t.$1, t.$2, t.$3])
        if (v.$3 == 3 && v.$2 < top + p) v,
  ];
  final right = mark.map((v) => v.$1).reduce((a, b) => a > b ? a : b);
  final markTop = mark.map((v) => v.$2).reduce((a, b) => a > b ? a : b);
  final first = right + BrailleSize.clearance + BrailleSize.dotRadius;
  final cells = List<int>.filled(count, 0);
  for (final (x, y) in apexes) {
    final cell = ((x - first + p / 2) / BrailleSize.cellSpacing).floor();
    final column = ((x - first - cell * BrailleSize.cellSpacing) / p).round();
    final row = ((markTop - p / 2 - y) / p).round();
    cells[cell] |= 1 << (3 * column + row);
  }
  return cells;
}

void main() {
  setUpAll(useCore);
  late final code = const QrEncoder().encode(_text);
  late final dark = code.modules.where((m) => m == 1).length;

  for (final label in ['menu 2', 'Quail tactile code']) {
    test('$label: closed, the right volume, readable both ways', () {
      final mesh = tactileMesh(code, label);
      final edges = meshEdges(mesh);
      expect(edges.open, 0);
      expect(edges.shared, 2 * diagonalTouches(code));
      final cells = brailleCells(label);
      var (w, h) = (0.0, 0.0);
      for (final (a, _, _) in mesh) {
        (w, h) = (a.$1 > w ? a.$1 : w, a.$2 > h ? a.$2 : h);
      }
      final dots = cells.fold(0, (n, c) => n + _dots(c));
      const p = BrailleSize.dotSpacing;
      final volume =
          w * h * 2 +
          dark * 4 * 1 +
          p * 3 * p * 1 +
          dots * domeVolume(BrailleSize.dotRadius, BrailleSize.dotHeight);
      expect(meshVolume(mesh), closeTo(volume, 1e-6));
      expect(_readBraille(mesh, cells.length), cells);
      final view = topView(mesh, 3, 4 + 3 * p + 1, 2);
      final scan = decodeFrame(
        FrameView(pixels: view.gray, width: view.width, height: view.height),
      );
      expect(scan.results.firstOrNull?.text, _text);
      expect(w, label.length > 10 ? greaterThan(66) : 66);
      final stl = tactileStl(code, label);
      expect(stl.length, 84 + 50 * mesh.length);
      expect(
        ByteData.sublistView(stl).getUint32(80, Endian.little),
        mesh.length,
      );
    });
  }

  test('a quiet zone and a label are needed', () {
    expect(() => tactileMesh(code, ''), throwsArgumentError);
    expect(() => tactileMesh(code, 'a', quietZone: 0), throwsArgumentError);
    expect(() => tactileMesh(code, 'a?'), throwsArgumentError);
  });
}

int _dots(int cell) =>
    [for (var d = 0; d < 6; d++) cell >> d & 1].fold(0, (a, b) => a + b);
