import 'dart:math';

import 'package:meta/meta.dart';
import 'package:quail/src/curved/qr_warp.dart';

/// A code on a cylinder, such as a bottle or a cup (ADR 0070), seen square
/// on to its axis from [distanceMm] in front of its nearest point.
/// [turnDegrees] turns the cylinder about its axis, as a bottle turned
/// away from the eye.
@immutable
final class QrCylinderWarp implements QrWarp {
  /// Creates the warp.
  const factory({
    required double diameterMm,
    required double distanceMm,
    double turnDegrees,
  }) = QrCylinderWarp._;

  const new _({
    required this.diameterMm,
    required this.distanceMm,
    this.turnDegrees = 0,
  });

  /// Diameter of the cylinder in millimetres.
  final double diameterMm;

  /// From the eye to the nearest point of the cylinder, in millimetres.
  final double distanceMm;

  /// Turn of the cylinder about its axis, in degrees.
  final double turnDegrees;

  double get _r => diameterMm / 2;

  double get _axis => distanceMm + _r;

  double get _shift => _r * turnDegrees * pi / 180;

  @override
  bool get straight => false;

  @override
  ({double x, double y})? toPrint(double u, double v) {
    final (r, l, d) = (_r, _axis, distanceMm);
    final a = u * u + d * d;
    final disc = l * l * d * d - a * (l * l - r * r);
    if (disc < 0) return null;
    final t = (l * d - sqrt(disc)) / a;
    return (x: r * atan2(u * t, l - d * t) + _shift, y: v * t);
  }

  @override
  ({double u, double v})? toView(double x, double y) {
    final angle = (x - _shift) / _r;
    if (angle.abs() >= acos(_r / _axis)) return null;
    final z = _axis - _r * cos(angle);
    return (u: _r * sin(angle) * distanceMm / z, v: y * distanceMm / z);
  }
}
