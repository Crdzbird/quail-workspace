import 'package:flutter/rendering.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/brush/qr_brush.dart';

/// Paints a picture code's sub-cells with a [quietZone] of modules,
/// [foreground] on [background].
final class PicturePainter extends CustomPainter {
  /// Paints [picture].
  const factory(
    QrPicture picture,
    int quietZone,
    QrBrush foreground,
    QrBrush background,
  ) = PicturePainter._;

  const new _(this.picture, this.quietZone, this.foreground, this.background);

  /// The picture code.
  final QrPicture picture;

  /// Light margin in modules.
  final int quietZone;

  /// Brush of dark sub-cells.
  final QrBrush foreground;

  /// Brush of the ground.
  final QrBrush background;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final side = picture.side;
    final k = size.shortestSide / (side + 6 * quietZone);
    final pad = 3 * quietZone * k;
    final path = Path();
    for (var y = 0; y < side; y++) {
      var x = 0;
      while (x < side) {
        if (picture.cells[y * side + x] == 0) {
          x++;
          continue;
        }
        final start = x;
        while (x < side && picture.cells[y * side + x] == 1) {
          x++;
        }
        path.addRect(
          Rect.fromLTWH(pad + start * k, pad + y * k, (x - start) * k, k),
        );
      }
    }
    canvas
      ..drawRect(rect, background.toPaint(rect))
      ..drawPath(path, foreground.toPaint(rect));
  }

  @override
  bool shouldRepaint(PicturePainter oldDelegate) =>
      oldDelegate.picture != picture ||
      oldDelegate.foreground != foreground ||
      oldDelegate.background != background;
}
