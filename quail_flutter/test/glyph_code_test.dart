import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

import 'helpers/capture.dart';

const String _data = 'https://example.com/glyphs';

Path _heart() => Path()
  ..moveTo(0.5, 0.95)
  ..cubicTo(0.05, 0.62, -0.02, 0.28, 0.2, 0.12)
  ..cubicTo(0.34, 0.02, 0.46, 0.1, 0.5, 0.22)
  ..cubicTo(0.54, 0.1, 0.66, 0.02, 0.8, 0.12)
  ..cubicTo(1.02, 0.28, 0.95, 0.62, 0.5, 0.95)
  ..close();

void main() {
  test('a path becomes a glyph', () {
    final heart = glyphFromPath(_heart());
    expect(heart.polygons.single.length, greaterThan(40));
    expect(heart.area, greaterThan(0.5));
  });

  for (final (name, module, ball) in [
    ('hexagons', QrGlyph.regular(6), null),
    ('stars', QrGlyph.star(5), QrGlyph.star(5)),
    ('four point stars', QrGlyph.star(4), QrGlyph.regular(8)),
  ]) {
    testWidgets('$name read back', (tester) async {
      expect(module.check(), isEmpty);
      await tester.pumpWidget(
        frame(
          QuailGlyphCode(data: _data, module: module, ball: ball),
          size: 360,
        ),
      );
      expect(await decodeCapture(tester), _data);
    });
  }
}
