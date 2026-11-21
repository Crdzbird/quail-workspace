import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

const _gold = QrColor(0xFFF5C518);
const _amber = QrColor(0xFFE67E22);
const _red = QrColor(0xFFC0392B);

Future<void> main() async {
  await useCore();
  final code = const QrEncoder().encode('https://example.com/palette');
  const style = QrStyle(
    data: ModuleStyle(shape: ModuleShape.circle, scale: 0.85),
    silhouette: QrSilhouette.circle,
    silhouetteFit: SilhouetteFit.seamless,
    paletteSize: 3,
  );

  test('data and decoration layers carry palette slots', () {
    final g = const QrRenderer(style: style).geometry(code);
    for (final layer in g.layers) {
      final coloured = {
        LayerRole.data,
        LayerRole.decoration,
        LayerRole.decorationEdge,
      }.contains(layer.role);
      expect(layer.palette, coloured, reason: layer.role.name);
      if (coloured) {
        expect(layer.groups.every((s) => s < 3), isTrue);
      }
    }
    expect(
      const QrRenderer().geometry(code).layers.any((l) => l.palette),
      isFalse,
    );
  });

  test('exports colour each slot and the code still reads back', () {
    final g = const QrRenderer(style: style).geometry(code);
    final svg = g.toSvg(const QrExportOptions(palette: [_gold, _amber, _red]));
    for (final hex in ['#f5c518', '#e67e22', '#c0392b']) {
      expect(svg, contains(hex));
    }
    expect(g.toSvg(), isNot(contains('#f5c518')));
    expect(g.toPdf(const QrExportOptions(palette: [_gold])), isNot(g.toPdf()));
    expect(
      const QrVerifier().verifyText(g, 'https://example.com/palette').matches,
      isTrue,
    );
    expect(
      () => g.toSvg(QrExportOptions(palette: List.filled(17, _gold))),
      throwsA(isA<QuailException>()),
    );
    expect(
      () => const QrRenderer(style: QrStyle(paletteSize: 17)).geometry(code),
      throwsA(isA<QuailException>()),
    );
  });
}
