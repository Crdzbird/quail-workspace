import 'package:flutter/widgets.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/brush/qr_brush.dart';
import 'package:quail_flutter/src/brush/solid_brush.dart';
import 'package:quail_flutter/src/glyph/glyph_painter.dart';

/// A code with a hidden watermark in its module shapes (ADR 0078), made
/// by `watermarkCode` and read back by `readWatermark`; every scanner
/// reads the code itself as usual.
final class QuailWatermarkCode extends StatelessWidget {
  /// Draws [watermark].
  const factory({
    required QrWatermark watermark,
    QrBrush foreground,
    QrBrush background,
    int quietZone,
    Key? key,
  }) = QuailWatermarkCode._;

  const new _({
    required this.watermark,
    this.foreground = const SolidBrush(Color(0xFF000000)),
    this.background = const SolidBrush(Color(0xFFFFFFFF)),
    this.quietZone = 4,
    super.key,
  });

  /// The watermarked code.
  final QrWatermark watermark;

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
        polygons: watermark.polygons(quietZone: quietZone),
        side: watermark.code.size + 2 * quietZone,
        foreground: foreground,
        background: background,
      ),
    ),
  );
}
