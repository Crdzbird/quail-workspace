import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart' show immutable, listEquals;
import 'package:flutter/painting.dart' show Alignment;
import 'package:quail_flutter/src/brush/even_stops.dart';
import 'package:quail_flutter/src/brush/qr_brush.dart';

/// A radial gradient; [radius] is a fraction of the shorter side.
@immutable
final class RadialGradientBrush implements QrBrush {
  /// Creates a gradient through [colors] at optional [stops].
  const factory({
    required List<Color> colors,
    List<double>? stops,
    Alignment center,
    double radius,
  }) = RadialGradientBrush._;

  const new _({
    required this.colors,
    this.stops,
    this.center = Alignment.center,
    this.radius = 0.5,
  });

  @override
  final List<Color> colors;

  /// Positions of [colors] from 0 to 1, or null for even spacing.
  final List<double>? stops;

  /// Centre of the gradient.
  final Alignment center;

  /// Radius as a fraction of the shorter side of the bounds.
  final double radius;

  @override
  Paint toPaint(Rect bounds) => Paint()
    ..shader = Gradient.radial(
      center.withinRect(bounds),
      radius * math.min(bounds.width, bounds.height),
      colors,
      evenStops(colors, stops),
    );

  @override
  bool operator ==(Object other) =>
      other is RadialGradientBrush &&
      listEquals(other.colors, colors) &&
      listEquals(other.stops, stops) &&
      other.center == center &&
      other.radius == radius;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(colors),
    stops == null ? null : Object.hashAll(stops!),
    center,
    radius,
  );
}
