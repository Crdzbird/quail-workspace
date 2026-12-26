import 'dart:math';

import 'package:quail/src/maker/braille_size.dart';
import 'package:quail/src/maker/stl_mesh.dart';

const int _n = BrailleSize.sides;

const int _tiers = BrailleSize.tiers;

Vertex _ring(double cx, double cy, double r, int k, double z) {
  final a = 2 * pi * (k % _n) / _n;
  return (cx + r * cos(a), cy + r * sin(a), z);
}

/// Radius of ring [t] of a dome of base [radius] and [height]: a
/// spherical cap, ring 0 exactly [radius].
double domeRadius(double radius, double height, int t) {
  if (t == 0) {
    return radius;
  }
  final sphere = (radius * radius + height * height) / (2 * height);
  final up = height * t / _tiers - height + sphere;
  return sqrt(sphere * sphere - up * up);
}

/// Volume of a dome of base [radius] and [height] as [dottedTile] builds
/// it: stacked frustums of regular polygons and a pyramid on top.
double domeVolume(double radius, double height) {
  double area(double r) => _n / 2 * r * r * sin(2 * pi / _n);
  var volume = 0.0;
  for (var t = 0; t < _tiers; t++) {
    final a = area(domeRadius(radius, height, t));
    final b = t + 1 == _tiers ? 0.0 : area(domeRadius(radius, height, t + 1));
    volume += height / _tiers / 3 * (a + b + sqrt(a * b));
  }
  return volume;
}

/// The top of the cell [x0] to [x1], [y0] to [y1] at height [z] with a
/// dome of base [radius] and [height] in its centre (ADR 0067): the flat
/// part fans from each corner to a quarter of the dome's base, and the
/// dome is stacked rings with a point on top.
List<Triangle> dottedTile(
  double x0,
  double x1,
  double y0,
  double y1,
  double z,
  double radius,
  double height,
) {
  final (cx, cy) = ((x0 + x1) / 2, (y0 + y1) / 2);
  final corners = <Vertex>[(x1, y1, z), (x0, y1, z), (x0, y0, z), (x1, y0, z)];
  const m = _n ~/ 4;
  final out = <Triangle>[];
  Vertex ring(int t, int k) =>
      _ring(cx, cy, domeRadius(radius, height, t), k, z + height * t / _tiers);
  for (var q = 0; q < 4; q++) {
    for (var k = q * m; k < (q + 1) * m; k++) {
      out.add((corners[q], ring(0, k + 1), ring(0, k)));
    }
    out.add((corners[q], corners[(q + 1) % 4], ring(0, (q + 1) * m)));
  }
  final apex = (cx, cy, z + height);
  for (var k = 0; k < _n; k++) {
    for (var t = 0; t + 1 < _tiers; t++) {
      out
        ..add((ring(t, k), ring(t, k + 1), ring(t + 1, k + 1)))
        ..add((ring(t, k), ring(t + 1, k + 1), ring(t + 1, k)));
    }
    out.add((ring(_tiers - 1, k), ring(_tiers - 1, k + 1), apex));
  }
  return out;
}
