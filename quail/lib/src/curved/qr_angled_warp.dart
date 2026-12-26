import 'dart:math';

import 'package:meta/meta.dart';
import 'package:quail/src/curved/qr_warp.dart';

/// A code on a floor or a wall seen at an angle, an anamorphic print (ADR
/// 0070): the eye is [heightMm] from the surface, and its foot on the
/// surface is [distanceMm] from the code's centre. The code's top points
/// away from the viewer.
@immutable
final class QrAngledWarp implements QrWarp {
  /// Creates the warp.
  const factory({required double heightMm, required double distanceMm}) =
      QrAngledWarp._;

  const new _({required this.heightMm, required this.distanceMm});

  /// From the eye to the surface, in millimetres: the viewer's eye height
  /// for a floor.
  final double heightMm;

  /// Along the surface from the eye's foot to the code's centre, in
  /// millimetres.
  final double distanceMm;

  /// The angle between the line of sight and the surface, in degrees.
  double get elevationDegrees => atan2(heightMm, distanceMm) * 180 / pi;

  double get _sight => sqrt(heightMm * heightMm + distanceMm * distanceMm);

  @override
  bool get straight => true;

  @override
  ({double x, double y})? toPrint(double u, double v) {
    final (h, d, s) = (heightMm, distanceMm, _sight);
    final den = h + v * d / s;
    if (den <= 0) return null;
    final t = h / den;
    return (x: t * u, y: d - t * (d - v * h / s));
  }

  @override
  ({double u, double v})? toView(double x, double y) {
    final (h, d, s) = (heightMm, distanceMm, _sight);
    final den = h * h + d * (d - y);
    if (den <= 0) return null;
    final k = s * s / den;
    return (u: k * x, v: k * h * y / s);
  }
}
