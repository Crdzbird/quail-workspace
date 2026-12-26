import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/tactile_painter.dart';

const String _label = 'menu 2';

/// A tactile code seen from above, its braille label and the STL size.
Widget tactileDemo() {
  final code = const QrEncoder().encode('https://example.com/menu');
  final mesh = tactileMesh(code, _label);
  var (width, height) = (0.0, 0.0);
  for (final (a, _, _) in mesh) {
    (width, height) = (
      a.$1 > width ? a.$1 : width,
      a.$2 > height ? a.$2 : height,
    );
  }
  final braille = String.fromCharCodes(
    brailleCells(_label).map((c) => 0x2800 + c),
  );
  final kb = (tactileStl(code, _label).length / 1024).toStringAsFixed(1);
  return Row(
    children: [
      SizedBox(
        width: 170,
        height: 170 * height / width,
        child: CustomPaint(painter: TactilePainter(mesh, width, height, 2)),
      ),
      const SizedBox(width: 16),
      Text(
        'label "$_label" in braille: $braille\n'
        '${mesh.length} triangles, STL $kb KB\n'
        'plate ${width.toStringAsFixed(1)} by '
        '${height.toStringAsFixed(1)} mm',
      ),
    ],
  );
}
