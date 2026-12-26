import 'package:flutter/rendering.dart';
import 'package:quail/quail.dart';

/// Paints a colour-layered code (ADR 0077) on white with a [quietZone] of
/// modules: one path per module colour, each row's runs merged.
final class ColorLayersPainter extends CustomPainter {
  /// Paints [layers].
  const factory(QrColorLayers layers, int quietZone) = ColorLayersPainter._;

  const new _(this.layers, this.quietZone);

  /// The layers.
  final QrColorLayers layers;

  /// Light margin in modules.
  final int quietZone;

  @override
  void paint(Canvas canvas, Size size) {
    final n = layers.size;
    final k = size.shortestSide / (n + 2 * quietZone);
    final paths = <int, Path>{};
    for (var y = 0; y < n; y++) {
      var x = 0;
      while (x < n) {
        final c = layers.colorAt(x, y);
        final start = x;
        while (x < n && layers.colorAt(x, y) == c) {
          x++;
        }
        paths
            .putIfAbsent(c, Path.new)
            .addRect(
              Rect.fromLTWH(
                (quietZone + start) * k,
                (quietZone + y) * k,
                (x - start) * k,
                k,
              ),
            );
      }
    }
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFFFFFF),
    );
    for (final MapEntry(:key, :value) in paths.entries) {
      canvas.drawPath(value, Paint()..color = Color(key));
    }
  }

  @override
  bool shouldRepaint(ColorLayersPainter oldDelegate) =>
      oldDelegate.layers != layers || oldDelegate.quietZone != quietZone;
}
