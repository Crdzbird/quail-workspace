import 'package:flutter/rendering.dart';

/// Paints a zoom track filled to [share] with a knob.
final class ZoomTrack extends CustomPainter {
  /// Creates the painter.
  factory(double share) = ZoomTrack._;

  new _(this.share);

  /// Filled share, 0 to 1.
  final double share;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final x = size.width * share.clamp(0, 1);
    final line = Paint()
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(
        Offset(0, y),
        Offset(size.width, y),
        line..color = const Color(0x66FFFFFF),
      )
      ..drawLine(
        Offset(0, y),
        Offset(x, y),
        line..color = const Color(0xFFFFFFFF),
      )
      ..drawCircle(Offset(x, y), 10, Paint()..color = const Color(0xFFFFFFFF));
  }

  @override
  bool shouldRepaint(ZoomTrack oldDelegate) => oldDelegate.share != share;
}
