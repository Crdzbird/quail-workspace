import 'package:flutter/rendering.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/brush/qr_brush.dart';

/// Paints a Micro QR symbol with a [quietZone], [foreground] modules on
/// [background].
final class MicroPainter extends CustomPainter {
  /// Paints [code].
  const factory(
    QrMicroCode code,
    int quietZone,
    QrBrush foreground,
    QrBrush background,
  ) = MicroPainter._;

  const new _(this.code, this.quietZone, this.foreground, this.background);

  /// The symbol.
  final QrMicroCode code;

  /// Light margin in modules.
  final int quietZone;

  /// Brush of dark modules.
  final QrBrush foreground;

  /// Brush of the ground.
  final QrBrush background;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final k = size.shortestSide / (code.size + 2 * quietZone);
    final path = Path();
    for (var y = 0; y < code.size; y++) {
      for (var x = 0; x < code.size; x++) {
        if (code.modules[y * code.size + x] == 1) {
          path.addRect(
            Rect.fromLTWH((x + quietZone) * k, (y + quietZone) * k, k, k),
          );
        }
      }
    }
    canvas
      ..drawRect(rect, background.toPaint(rect))
      ..drawPath(path, foreground.toPaint(rect));
  }

  @override
  bool shouldRepaint(MicroPainter oldDelegate) =>
      oldDelegate.code != code ||
      oldDelegate.foreground != foreground ||
      oldDelegate.background != background;
}
