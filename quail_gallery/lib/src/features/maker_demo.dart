import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/outline_painter.dart';

final QrCode _code = const QrEncoder().encode('https://pub.dev/packages/quail');

String _kb(int bytes) => '${(bytes / 1024).toStringAsFixed(1)} KB';

/// Cutting outlines and file sizes of the maker exports.
Widget makerDemo() {
  final loops = moduleOutlines(_code);
  final stl = codeStl(_code);
  return Row(
    children: [
      SizedBox.square(
        dimension: 170,
        child: CustomPaint(painter: OutlinePainter(loops, _code.size + 8)),
      ),
      const SizedBox(width: 16),
      Text(
        '${loops.length} cut outlines\n'
        'SVG ${_kb(outlineSvg(_code).length)}, '
        'DXF ${_kb(outlineDxf(_code).length)}\n'
        'STL ${(stl.length - 84) ~/ 50} triangles, ${_kb(stl.length)}',
      ),
    ],
  );
}
