import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:quail_flutter/src/icons/draw_swiss_cross.dart';
import 'package:quail_flutter/src/icons/qr_icon.dart';

Paint _pen() => Paint()
  ..color = const Color(0xFF000000)
  ..style = PaintingStyle.stroke
  ..strokeWidth = 2.2
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

RRect _box(double l, double t, double r, double b, double radius) =>
    RRect.fromLTRBR(l, t, r, b, Radius.circular(radius));

/// Draws [icon] in black on [canvas], [size] wide, on a 24 unit grid.
void drawIcon(Canvas canvas, QrIcon icon, double size) {
  final u = size / 24;
  canvas
    ..save()
    ..scale(u);
  final pen = _pen();
  final ink = Paint()..color = const Color(0xFF000000);
  switch (icon) {
    case QrIcon.link:
      canvas
        ..save()
        ..translate(12, 12)
        ..rotate(-math.pi / 4)
        ..drawRRect(_box(-9, -3.5, 1, 3.5, 3.5), pen)
        ..drawRRect(_box(-1, -3.5, 9, 3.5, 3.5), pen)
        ..restore();
    case QrIcon.wifi:
      for (final r in [4.0, 8.5, 13.0]) {
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(12, 20), radius: r),
          -math.pi * 0.78,
          math.pi * 0.56,
          false,
          pen,
        );
      }
      canvas.drawCircle(const Offset(12, 20), 1.8, ink);
    case QrIcon.contact:
      canvas
        ..drawCircle(const Offset(12, 8), 4, pen)
        ..drawArc(
          const Rect.fromLTRB(4, 14, 20, 30),
          math.pi,
          math.pi,
          false,
          pen,
        );
    case QrIcon.mail:
      canvas
        ..drawRRect(_box(3, 5.5, 21, 18.5, 2), pen)
        ..drawPath(
          Path()
            ..moveTo(3.5, 6.5)
            ..lineTo(12, 13)
            ..lineTo(20.5, 6.5),
          pen,
        );
    case QrIcon.phone:
      canvas
        ..drawRRect(_box(7, 2.5, 17, 21.5, 2.5), pen)
        ..drawCircle(const Offset(12, 18), 1.2, ink);
    case QrIcon.location:
      canvas
        ..drawPath(
          Path()
            ..moveTo(12, 22)
            ..cubicTo(5, 14.5, 5, 11.5, 5, 9.5)
            ..arcToPoint(
              const Offset(19, 9.5),
              radius: const Radius.circular(7),
            )
            ..cubicTo(19, 11.5, 19, 14.5, 12, 22)
            ..close(),
          pen,
        )
        ..drawCircle(const Offset(12, 9.5), 2.5, pen);
    case QrIcon.calendar:
      canvas
        ..drawRRect(_box(3.5, 5, 20.5, 20.5, 2), pen)
        ..drawLine(const Offset(3.5, 10), const Offset(20.5, 10), pen)
        ..drawLine(const Offset(8, 2.5), const Offset(8, 6.5), pen)
        ..drawLine(const Offset(16, 2.5), const Offset(16, 6.5), pen);
    case QrIcon.swissCross:
      drawSwissCross(canvas);
    case QrIcon.payment:
      canvas
        ..drawRRect(_box(2.5, 5.5, 21.5, 18.5, 2), pen)
        ..drawRect(const Rect.fromLTRB(2.5, 8.5, 21.5, 11.5), ink)
        ..drawLine(const Offset(6, 15), const Offset(10, 15), pen);
  }
  canvas.restore();
}
