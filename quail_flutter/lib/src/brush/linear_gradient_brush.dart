import 'dart:ui';

import 'package:flutter/painting.dart' show Alignment;
import 'package:quail_flutter/src/brush/qr_brush.dart';

/// A linear gradient between two alignments of the code's bounds.
final class LinearGradientBrush implements QrBrush {
  /// Creates a gradient through [colors] at optional [stops].
  const factory({
    required List<Color> colors,
    List<double>? stops,
    Alignment begin,
    Alignment end,
  }) = LinearGradientBrush._;

  const new _({
    required this.colors,
    this.stops,
    this.begin = Alignment.topLeft,
    this.end = Alignment.bottomRight,
  });

  @override
  final List<Color> colors;

  /// Positions of [colors] from 0 to 1, or null for even spacing.
  final List<double>? stops;

  /// Start of the gradient.
  final Alignment begin;

  /// End of the gradient.
  final Alignment end;

  @override
  Paint toPaint(Rect bounds) => Paint()
    ..shader = Gradient.linear(
      begin.withinRect(bounds),
      end.withinRect(bounds),
      colors,
      stops,
    );
}
