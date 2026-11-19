import 'dart:math' as math;

import 'dart:ui';

import 'package:flutter/painting.dart' show Alignment;
import 'package:quail_flutter/src/brush/qr_brush.dart';

/// A sweep (conic) gradient around [center].
final class SweepGradientBrush implements QrBrush {
  /// Creates a gradient through [colors] at optional [stops].
  const factory({
    required List<Color> colors,
    List<double>? stops,
    Alignment center,
    double startAngle,
    double endAngle,
  }) = SweepGradientBrush._;

  const new _({
    required this.colors,
    this.stops,
    this.center = Alignment.center,
    this.startAngle = 0,
    this.endAngle = math.pi * 2,
  });

  @override
  final List<Color> colors;

  /// Positions of [colors] from 0 to 1, or null for even spacing.
  final List<double>? stops;

  /// Centre of the sweep.
  final Alignment center;

  /// Start angle in radians.
  final double startAngle;

  /// End angle in radians.
  final double endAngle;

  @override
  Paint toPaint(Rect bounds) => Paint()
    ..shader = Gradient.sweep(
      center.withinRect(bounds),
      colors,
      stops,
      TileMode.clamp,
      startAngle,
      endAngle,
    );
}
