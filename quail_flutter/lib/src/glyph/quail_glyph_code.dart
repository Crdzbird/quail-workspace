import 'package:flutter/widgets.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/brush/qr_brush.dart';
import 'package:quail_flutter/src/brush/solid_brush.dart';
import 'package:quail_flutter/src/glyph/glyph_painter.dart';

/// A code drawn with your own glyphs (ADR 0050): [module] for every dark
/// module and [ball] for the finder balls, with square finder frames and
/// alignment patterns. Check glyphs with `QrGlyph.check` first.
final class QuailGlyphCode extends StatelessWidget {
  /// Creates the code of [data].
  const factory({
    required String data,
    required QrGlyph module,
    QrGlyph? ball,
    QrBrush foreground,
    QrBrush background,
    EncodeOptions encodeOptions,
    int quietZone,
    Key? key,
  }) = QuailGlyphCode._;

  const new _({
    required this.data,
    required this.module,
    this.ball,
    this.foreground = const SolidBrush(Color(0xFF000000)),
    this.background = const SolidBrush(Color(0xFFFFFFFF)),
    this.encodeOptions = const EncodeOptions(),
    this.quietZone = 4,
    super.key,
  });

  /// The text to encode.
  final String data;

  /// The glyph of dark modules.
  final QrGlyph module;

  /// The glyph of finder balls, or null for squares.
  final QrGlyph? ball;

  /// Brush of the dark parts.
  final QrBrush foreground;

  /// Brush of the ground.
  final QrBrush background;

  /// How to encode [data].
  final EncodeOptions encodeOptions;

  /// Light margin in modules.
  final int quietZone;

  @override
  Widget build(BuildContext context) {
    final code = QrEncoder(options: encodeOptions).encode(data);
    return AspectRatio(
      aspectRatio: 1,
      child: CustomPaint(
        painter: GlyphPainter(
          polygons: glyphPolygons(
            code,
            module,
            ball: ball,
            quietZone: quietZone,
          ),
          side: code.size + 2 * quietZone,
          foreground: foreground,
          background: background,
        ),
      ),
    );
  }
}
