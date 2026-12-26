import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// Paints a gray8 [photo] scaled to fit, one rectangle per [step] by
/// [step] pixels, sampled at each block's corner.
final class GrayPainter extends CustomPainter {
  /// Paints [photo].
  const factory(FrameView photo, {int step}) = GrayPainter._;

  const new _(this.photo, {this.step = 4});

  /// The photo.
  final FrameView photo;

  /// Pixels per painted block.
  final int step;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / photo.width;
    final paint = Paint();
    for (var y = 0; y < photo.height; y += step) {
      for (var x = 0; x < photo.width; x += step) {
        final v = photo.pixels[y * photo.rowStride + x];
        paint.color = Color.fromARGB(255, v, v, v);
        canvas.drawRect(
          Rect.fromLTWH(
            x * scale,
            y * scale,
            step * scale + 0.5,
            step * scale + 0.5,
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(GrayPainter oldDelegate) =>
      oldDelegate.photo != photo || oldDelegate.step != step;
}
