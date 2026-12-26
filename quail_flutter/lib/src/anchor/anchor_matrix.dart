import 'package:flutter/widgets.dart';

/// The perspective transform that maps a box of [size] onto the
/// quadrilateral [corners] (ADR 0073): the box's top left, top right,
/// bottom right and bottom left land exactly on the four corners, in that
/// order, with straight lines kept straight (P. Heckbert's square to quad
/// closed form). A degenerate quadrilateral maps everything to its first
/// corner.
Matrix4 anchorMatrix(List<Offset> corners, Size size) {
  final [p0, p1, p2, p3] = corners;
  final sx = p0.dx - p1.dx + p2.dx - p3.dx;
  final sy = p0.dy - p1.dy + p2.dy - p3.dy;
  final (dx1, dx2) = (p1.dx - p2.dx, p3.dx - p2.dx);
  final (dy1, dy2) = (p1.dy - p2.dy, p3.dy - p2.dy);
  final den = dx1 * dy2 - dx2 * dy1;
  final m = Matrix4.zero()
    ..setEntry(0, 3, p0.dx)
    ..setEntry(1, 3, p0.dy)
    ..setEntry(2, 2, 1)
    ..setEntry(3, 3, 1);
  if (den.abs() < 1e-12 || size.isEmpty) {
    return m;
  }
  final g = (sx * dy2 - dx2 * sy) / den;
  final h = (dx1 * sy - sx * dy1) / den;
  return m
    ..setEntry(0, 0, (p1.dx - p0.dx + g * p1.dx) / size.width)
    ..setEntry(0, 1, (p3.dx - p0.dx + h * p3.dx) / size.height)
    ..setEntry(1, 0, (p1.dy - p0.dy + g * p1.dy) / size.width)
    ..setEntry(1, 1, (p3.dy - p0.dy + h * p3.dy) / size.height)
    ..setEntry(3, 0, g / size.width)
    ..setEntry(3, 1, h / size.height);
}
