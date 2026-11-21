import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

import 'helpers/capture.dart';

void main() {
  test('looks map to brushes of their fill mode', () {
    for (final (mode, type) in [
      (QrFillMode.solid, SolidBrush),
      (QrFillMode.linearGradient, LinearGradientBrush),
      (QrFillMode.palette, PaletteBrush),
    ]) {
      final look = 'brush'.randomLook(
        options: QrRandomOptions(colors: QrRandomColors(modes: [mode])),
      );
      expect(look.fill.runtimeType, type);
      expect(look.brushes.layers[LayerRole.finderFrame], isA<SolidBrush>());
    }
  });

  for (final seed in [1, 2, 3, 4]) {
    testWidgets('random code $seed paints and decodes', (tester) async {
      final data = 'https://example.com/random/$seed';
      await tester.pumpWidget(frame(data.toRandomQuailCode(seed: seed)));
      expect(await decodeCapture(tester), data);
    });
  }

  testWidgets('a random code with a logo decodes', (tester) async {
    const data = 'https://example.com/random/logo';
    final png = await tester.runAsync(
      () async => await pngOf(await solidImage(0xFFE91E63)),
    );
    await tester.pumpWidget(
      frame(data.toRandomQuailCode(seed: 9, logo: MemoryImage(png!))),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    expect(await decodeCapture(tester), data);
  });
}
