import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

import 'helpers/capture.dart';

const _data = 'https://example.com/palette';
const _colors = [Color(0xFF8E2DE2), Color(0xFFE91E63), Color(0xFF1565C0)];
const _style = QrStyle(
  data: ModuleStyle(shape: ModuleShape.circle, scale: 0.85),
  paletteSize: 3,
);

void main() {
  test('palette layers split into one path per slot', () {
    final scene = buildScene(data: _data, style: _style);
    final i = scene.layers.indexWhere((l) => l.$1 == LayerRole.data);
    expect(scene.slots[i], hasLength(3));
    final finder = scene.layers.indexWhere(
      (l) => l.$1 == LayerRole.finderFrame,
    );
    expect(scene.slots[finder], isEmpty);
    expect(buildScene(data: _data).slots.every((s) => s.isEmpty), isTrue);
  });

  test('the contrast guard judges the worst palette colour', () {
    final report = brushContrast(
      const PaletteBrush([Color(0xFF000000), Color(0xFFEEEEEE)]),
      const SolidBrush(Color(0xFFFFFFFF)),
    );
    expect(report!.ratio, lessThan(1.2));
  });

  testWidgets('every palette colour is painted and the code decodes', (
    tester,
  ) async {
    await tester.pumpWidget(
      frame(
        const QuailCode(
          data: _data,
          style: _style,
          brushes: QuailBrushes(foreground: PaletteBrush(_colors)),
          contrast: QrContrastGuard(threshold: 1),
        ),
      ),
    );
    final boundary = tester.renderObject(
      find.byKey(const Key('capture')),
    ) as RenderRepaintBoundary;
    final rgba = await tester.runAsync(() async {
      final image = await boundary.toImage();
      return (await image.toByteData())!.buffer.asUint8List();
    });
    final seen = <int>{};
    for (var i = 0; i < rgba!.length; i += 4) {
      seen.add(0xFF000000 | rgba[i] << 16 | rgba[i + 1] << 8 | rgba[i + 2]);
    }
    for (final c in _colors) {
      expect(seen, contains(c.toARGB32()));
    }
    expect(await decodeCapture(tester), _data);
  });
}
