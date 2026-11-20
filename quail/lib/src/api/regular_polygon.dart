import 'dart:math' as math;

/// The vertices of a regular polygon with [sides] (3 to 64) on the unit
/// circle, the first at the top, turned clockwise by [rotation] radians.
/// Throws an [ArgumentError] for other side counts.
List<(double, double)> regularPolygon(int sides, double rotation) {
  if (sides < 3 || sides > 64) {
    throw ArgumentError.value(sides, 'sides', 'must be 3 to 64');
  }
  return [
    for (var i = 0; i < sides; i++)
      (
        math.cos(-math.pi / 2 + rotation + 2 * math.pi * i / sides),
        math.sin(-math.pi / 2 + rotation + 2 * math.pi * i / sides),
      ),
  ];
}
