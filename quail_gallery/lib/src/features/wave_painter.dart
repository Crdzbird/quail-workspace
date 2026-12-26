import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

/// Paints a sound's waveform: for each pixel column a vertical line from
/// the lowest to the highest sample it covers.
final class WavePainter extends CustomPainter {
  /// Paints [samples] in [color].
  const factory(Float32List samples, Color color) = WavePainter._;

  const new _(this.samples, this.color);

  /// The sound, from -1 to 1.
  final Float32List samples;

  /// The line colour.
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    final columns = size.width.floor();
    final per = samples.length / columns;
    final mid = size.height / 2;
    for (var x = 0; x < columns; x++) {
      var (lo, hi) = (0.0, 0.0);
      for (var i = (x * per).floor(); i < ((x + 1) * per).floor(); i++) {
        final s = samples[i];
        (lo, hi) = (s < lo ? s : lo, s > hi ? s : hi);
      }
      canvas.drawLine(
        Offset(x + 0.5, mid - hi.clamp(-1, 1) * mid),
        Offset(x + 0.5, mid - lo.clamp(-1, 1) * mid),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(WavePainter oldDelegate) =>
      oldDelegate.samples != samples || oldDelegate.color != color;
}
