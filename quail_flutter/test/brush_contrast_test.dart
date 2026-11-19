import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

import 'helpers/capture.dart';

void main() {
  const bounds = Rect.fromLTWH(0, 0, 100, 100);
  const colors = [Color(0xFF000000), Color(0xFF3333AA)];

  test('every brush produces a paint and lists its colours', () async {
    final image = await solidImage(0xFF808080, size: 8);
    final brushes = <QrBrush>[
      const SolidBrush(Color(0xFF112233)),
      const LinearGradientBrush(colors: colors),
      const RadialGradientBrush(colors: colors),
      const SweepGradientBrush(colors: colors),
      ImageBrush(image),
      ShaderBrush((b) => Gradient.linear(b.topLeft, b.bottomRight, colors)),
    ];
    for (final brush in brushes) {
      expect(brush.toPaint(bounds), isA<Paint>());
    }
    expect(brushes.first.colors, [const Color(0xFF112233)]);
    expect(brushes[1].colors, colors);
    expect(brushes[4].colors, isEmpty);
    expect(brushes[5].colors, isEmpty);
  });

  test('contrast ratios follow WCAG', () {
    expect(
      contrastRatio(const Color(0xFF000000), const Color(0xFFFFFFFF)),
      closeTo(21, 1e-9),
    );
    final weak = brushContrast(
      const SolidBrush(Color(0xFF777777)),
      const SolidBrush(Color(0xFF999999)),
    )!;
    expect(weak.ok, isFalse);
    expect(
      brushContrast(
        const SolidBrush(Color(0xFF000000)),
        const SolidBrush(Color(0xFFFFFFFF)),
      )!.ok,
      isTrue,
    );
    expect(
      brushContrast(
        ShaderBrush((b) => Gradient.linear(b.topLeft, b.bottomRight, colors)),
        const SolidBrush(Color(0xFFFFFFFF)),
      ),
      isNull,
    );
  });

  test('image contrast adds a veil only for dark backgrounds', () {
    final scene = buildScene(data: 'veil');
    Uint8List rgba(int v) => Uint8List.fromList(
      List.generate(4 * 16 * 16, (i) => i % 4 == 3 ? 255 : v),
    );
    final dark = imageContrast(
      rgba: rgba(40),
      width: 16,
      height: 16,
      scene: scene,
      foreground: const Color(0xFF000000),
    );
    expect(dark.veil, greaterThan(0));
    expect(dark.ok, isTrue);
    final light = imageContrast(
      rgba: rgba(240),
      width: 16,
      height: 16,
      scene: scene,
      foreground: const Color(0xFF000000),
    );
    expect((light.veil, light.ok), (0.0, true));
    final strict = imageContrast(
      rgba: rgba(40),
      width: 16,
      height: 16,
      scene: scene,
      foreground: const Color(0xFF000000),
      adjust: false,
    );
    expect((strict.veil, strict.ok), (0.0, false));
  });
}
