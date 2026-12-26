import 'package:flutter/painting.dart';

/// Draws the Swiss QR-bill cross on a 24 unit grid: a white border, a
/// black square and a white cross in the flag's proportions.
void drawSwissCross(Canvas canvas) {
  final white = Paint()..color = const Color(0xFFFFFFFF);
  final black = Paint()..color = const Color(0xFF000000);
  canvas
    ..drawRect(const Rect.fromLTRB(0, 0, 24, 24), white)
    ..drawRect(const Rect.fromLTRB(1.5, 1.5, 22.5, 22.5), black)
    ..drawRect(const Rect.fromLTRB(10.03, 5.44, 13.97, 18.56), white)
    ..drawRect(const Rect.fromLTRB(5.44, 10.03, 18.56, 13.97), white);
}
