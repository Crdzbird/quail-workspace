import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

const String _data = 'https://example.com/glyphs';

Path _heart() => Path()
  ..moveTo(0.5, 0.95)
  ..cubicTo(0.05, 0.62, -0.02, 0.28, 0.2, 0.12)
  ..cubicTo(0.34, 0.02, 0.46, 0.1, 0.5, 0.22)
  ..cubicTo(0.54, 0.1, 0.66, 0.02, 0.8, 0.12)
  ..cubicTo(1.02, 0.28, 0.95, 0.62, 0.5, 0.95)
  ..close();

String _verdict(QrGlyph g) => switch (g.check()) {
  [] => 'passes',
  final issues => issues.map((i) => i.name).join(', '),
};

Widget _glyph(String name, QrGlyph module, {QrGlyph? ball}) => Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    SizedBox.square(
      dimension: 150,
      child: QuailGlyphCode(
        data: _data,
        module: module,
        ball: ball,
        foreground: const SolidBrush(Color(0xFF3B0D4C)),
      ),
    ),
    const SizedBox(height: 4),
    Text('$name: ${_verdict(module)}', style: const TextStyle(fontSize: 11)),
  ],
);

/// Codes drawn with custom glyphs, and what the glyph check says.
Widget glyphsDemo() => Wrap(
  spacing: 16,
  runSpacing: 16,
  children: [
    _glyph('hexagon', QrGlyph.regular(6), ball: QrGlyph.regular(6)),
    _glyph('star', QrGlyph.star(5), ball: QrGlyph.star(5)),
    _glyph('heart', glyphFromPath(_heart()), ball: glyphFromPath(_heart())),
    _glyph('thin dot', QrGlyph.regular(16, radius: 0.3)),
  ],
);
