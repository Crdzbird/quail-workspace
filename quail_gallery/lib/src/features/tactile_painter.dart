import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// Paints a tactile code's mesh seen from above: everything raised above
/// the plate dark, the plate light.
final class TactilePainter extends CustomPainter {
  /// Paints [mesh], whose plate is [width] by [height] millimetres and
  /// [base] thick.
  const factory(List<Triangle> mesh, double width, double height, double base) =
      TactilePainter._;

  const new _(this.mesh, this.width, this.height, this.base);

  /// The triangles, in millimetres, y up.
  final List<Triangle> mesh;

  /// Plate width in millimetres.
  final double width;

  /// Plate height in millimetres.
  final double height;

  /// Plate thickness in millimetres.
  final double base;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / width;
    Offset at(Vertex v) => Offset(v.$1 * k, (height - v.$2) * k);
    final raised = Path();
    for (final (a, b, c) in mesh) {
      if (a.$3 > base || b.$3 > base || c.$3 > base) {
        raised.addPolygon([at(a), at(b), at(c)], true);
      }
    }
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = const Color(0xFFE8E4DA))
      ..drawPath(raised, Paint()..color = const Color(0xFF1B1F24));
  }

  @override
  bool shouldRepaint(TactilePainter oldDelegate) => oldDelegate.mesh != mesh;
}
