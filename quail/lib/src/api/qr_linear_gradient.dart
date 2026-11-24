import 'package:quail/src/api/qr_color.dart';

/// A linear gradient for SVG export (ADR 0028), laid across the whole
/// canvas the way quail_flutter's `LinearGradientBrush` lays one across a
/// code's bounds.
final class QrLinearGradient {
  /// Creates a gradient through [colors].
  const factory({
    required List<QrColor> colors,
    List<double>? stops,
    double angle,
  }) = QrLinearGradient._;

  const new _({required this.colors, this.stops, this.angle = 0});

  /// Two to sixteen colours from start to end.
  final List<QrColor> colors;

  /// Positions of [colors] from 0 to 1, never decreasing, one per colour,
  /// or null to space them evenly. Exports throw an [ArgumentError] when
  /// the counts differ.
  final List<double>? stops;

  /// Direction in degrees: 0 runs left to right, 90 top to bottom. The
  /// gradient runs through the centre, from the centre minus half the
  /// width times the cosine and half the height times the sine to the
  /// centre plus them.
  final double angle;
}
