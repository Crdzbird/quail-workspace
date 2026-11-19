import 'dart:io';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/golden_case.dart';

const _radius2 = CornerRadii(topLeft: 2, bottomRight: 2);
const _radius1 = CornerRadii(topLeft: 1, bottomRight: 1);
const _rounded2 = CornerRadii(
  topLeft: 2,
  topRight: 2,
  bottomRight: 2,
  bottomLeft: 2,
);
const _rounded1 = CornerRadii(
  topLeft: 1,
  topRight: 1,
  bottomRight: 1,
  bottomLeft: 1,
);

const Map<String, QrStyle> _styles = {
  'square+eyes-square': QrStyle(data: ModuleStyle(radius: 0)),
  'liquid+eyes-circle': QrStyle(
    data: ModuleStyle(shape: ModuleShape.liquid, radius: 0.5),
    finderFrame: EyeStyle(shape: EyeShape.circle),
    finderBall: EyeStyle(shape: EyeShape.circle),
    alignmentFrame: EyeStyle(shape: EyeShape.circle, mirror: false),
    alignmentBall: EyeStyle(shape: EyeShape.circle, mirror: false),
  ),
  'dots80+eyes-leaf': QrStyle(
    data: ModuleStyle(shape: ModuleShape.circle, scale: 0.8, radius: 0),
    finderFrame: EyeStyle(shape: EyeShape.rounded, radii: _radius2),
    finderBall: EyeStyle(shape: EyeShape.rounded, radii: _radius1),
  ),
  'silhouette-circle+connected': QrStyle(
    data: ModuleStyle(shape: ModuleShape.connected, radius: 0.5),
    finderFrame: EyeStyle(shape: EyeShape.rounded, radii: _rounded2),
    finderBall: EyeStyle(shape: EyeShape.rounded, radii: _rounded1),
    silhouette: Silhouette.circle,
  ),
  'quiet-zone-1': QrStyle(quietZone: 1),
};

void main() {
  final goldens = {
    for (final line in File('test/goldens/geometry.txt').readAsLinesSync())
      if (line.isNotEmpty) line.split(' ').first: line.split(' ').sublist(1),
  };
  final code = const QrEncoder().encode('https://example.com/geometry');

  for (final MapEntry(key: name, value: style) in _styles.entries) {
    test('$name matches the C++ goldens for IR, SVG, PDF and raster', () {
      final geometry = QrRenderer(style: style).geometry(code);
      final svg = geometry.toSvg();
      expect(fnv1a64(geometry.ir), goldens[name]![0]);
      expect(fnv1a64(bytesOf(svg)), goldens[name]![1]);
      expect(fnv1a64(geometry.toPdf()), goldens[name]![2]);
      expect(fnv1a64(geometry.rasterize(4).gray), goldens[name]![3]);
    });
  }
}
