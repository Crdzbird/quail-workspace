import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';
import '../../helpers/golden_case.dart';
import '../../helpers/linked_styles.dart';
import '../../helpers/test_files.dart';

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
    silhouette: QrSilhouette.circle,
  ),
  'quiet-zone-1': QrStyle(quietZone: 1),
};

final Map<String, QrStyle> _outlines = {
  'outline-circle': const QrStyle(silhouette: QrSilhouette.circle),
  'outline-circle-quiet-zone': const QrStyle(
    silhouette: QrSilhouette.circle,
    silhouetteFit: SilhouetteFit.quietZone,
  ),
  'outline-rounded-square': QrStyle(
    silhouette: QrSilhouette.roundedSquare(0.4),
  ),
  'outline-squircle-4': QrStyle(silhouette: QrSilhouette.squircle()),
  'outline-squircle-8': QrStyle(silhouette: QrSilhouette.squircle(8)),
  'outline-square-padding-2': const QrStyle(outerPadding: 2),
  'outline-circle-padding-2': const QrStyle(
    silhouette: QrSilhouette.circle,
    outerPadding: 2,
  ),
  'outline-hexagon': QrStyle(silhouette: QrSilhouette.polygon(6)),
  'outline-heart': QrStyle(silhouette: QrSilhouette.heart),
  'outline-star': QrStyle(silhouette: QrSilhouette.star),
  'outline-shield': QrStyle(silhouette: QrSilhouette.shield),
  'outline-speech-bubble': QrStyle(silhouette: QrSilhouette.speechBubble),
  'outline-heart-seamless': QrStyle(
    silhouette: QrSilhouette.heart,
    silhouetteFit: SilhouetteFit.seamless,
  ),
  'outline-circle-seamless': const QrStyle(
    silhouette: QrSilhouette.circle,
    silhouetteFit: SilhouetteFit.seamless,
  ),
};

Future<void> main() async {
  await useCore();
  final goldens = {
    for (final line in await readTestLines('test/goldens/geometry.txt'))
      line.split(' ').first: line.split(' ').sublist(1),
  };

  for (final MapEntry(key: name, value: style) in {
    ..._styles,
    ..._outlines,
    ...linkedStyles,
  }.entries) {
    test('$name matches the C++ goldens for IR, SVG, PDF and raster', () {
      final code = const QrEncoder().encode('https://example.com/geometry');
      final geometry = QrRenderer(style: style).geometry(code);
      final svg = geometry.toSvg();
      expect(fnv1a64(geometry.ir), goldens[name]![0]);
      expect(fnv1a64(bytesOf(svg)), goldens[name]![1]);
      expect(fnv1a64(geometry.toPdf()), goldens[name]![2]);
      expect(fnv1a64(geometry.rasterize(4).gray), goldens[name]![3]);
    });
  }
}
