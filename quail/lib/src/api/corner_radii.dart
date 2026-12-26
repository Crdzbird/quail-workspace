import 'package:quail/src/api/keyed_value.dart';

/// Per-corner radii in modules, given for the top-left finder.
final class CornerRadii with KeyedValue {
  /// Creates radii for each corner.
  const factory({
    double topLeft,
    double topRight,
    double bottomRight,
    double bottomLeft,
  }) = CornerRadii._;

  /// A leaf (ADR 0030): [radius] on the top-left and bottom-right corners,
  /// the two on the diagonal through the code's centre once mirrored, and
  /// sharp corners elsewhere.
  const factory leaf(double radius) = CornerRadii._leaf;

  const new _({
    this.topLeft = 0,
    this.topRight = 0,
    this.bottomRight = 0,
    this.bottomLeft = 0,
  });

  const new _leaf(double radius)
    : topLeft = radius,
      topRight = 0,
      bottomRight = radius,
      bottomLeft = 0;

  /// Top-left radius.
  final double topLeft;

  /// Top-right radius.
  final double topRight;

  /// Bottom-right radius.
  final double bottomRight;

  /// Bottom-left radius.
  final double bottomLeft;

  /// The radii in order top left, top right, bottom right, bottom left.
  List<double> get values => [topLeft, topRight, bottomRight, bottomLeft];

  @override
  Object get valueKey => (topLeft, topRight, bottomRight, bottomLeft);
}
