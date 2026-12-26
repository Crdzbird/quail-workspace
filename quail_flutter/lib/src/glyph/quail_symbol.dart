import 'package:flutter/widgets.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/brush/qr_brush.dart';
import 'package:quail_flutter/src/brush/solid_brush.dart';
import 'package:quail_flutter/src/glyph/glyph_painter.dart';

const QrGlyph _square = QrGlyph([
  [(0, 0), (1, 0), (1, 1), (0, 1)],
]);

/// A symbol that is already encoded, such as one of `splitCodes` (ADR
/// 0056), drawn with square modules or a [module] glyph.
final class QuailSymbol extends StatelessWidget {
  /// Draws [code].
  const factory({
    required QrCode code,
    QrGlyph module,
    QrBrush foreground,
    QrBrush background,
    int quietZone,
    Key? key,
  }) = QuailSymbol._;

  const new _({
    required this.code,
    this.module = _square,
    this.foreground = const SolidBrush(Color(0xFF000000)),
    this.background = const SolidBrush(Color(0xFFFFFFFF)),
    this.quietZone = 4,
    super.key,
  });

  /// The symbol.
  final QrCode code;

  /// The glyph of dark modules.
  final QrGlyph module;

  /// Brush of the dark parts.
  final QrBrush foreground;

  /// Brush of the ground.
  final QrBrush background;

  /// Light margin in modules.
  final int quietZone;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: CustomPaint(
      painter: GlyphPainter(
        polygons: glyphPolygons(code, module, quietZone: quietZone),
        side: code.size + 2 * quietZone,
        foreground: foreground,
        background: background,
      ),
    ),
  );
}
