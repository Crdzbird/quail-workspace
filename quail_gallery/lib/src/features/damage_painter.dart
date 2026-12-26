import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// Paints a damage map: dark red where a module matters most, pale where
/// losing it costs little, on a square root scale so data modules show.
final class DamagePainter extends CustomPainter {
  /// Paints [map].
  const factory(QrDamageMap map) = DamagePainter._;

  const new _(this.map);

  /// The map.
  final QrDamageMap map;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / map.size;
    final paint = Paint();
    for (var y = 0; y < map.size; y++) {
      for (var x = 0; x < map.size; x++) {
        paint.color = Color.lerp(
          const Color(0xFFFFF4E5),
          const Color(0xFF8E1B1B),
          sqrt(map.weightAt(x, y)),
        )!;
        canvas.drawRect(
          Rect.fromLTWH(x * cell, y * cell, cell + 0.5, cell + 0.5),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(DamagePainter oldDelegate) => oldDelegate.map != map;
}
