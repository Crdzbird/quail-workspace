/// Per-corner radii in modules, given for the top-left finder.
final class CornerRadii {
  /// Creates radii for each corner.
  const factory({
    double topLeft,
    double topRight,
    double bottomRight,
    double bottomLeft,
  }) = CornerRadii._;

  const new _({
    this.topLeft = 0,
    this.topRight = 0,
    this.bottomRight = 0,
    this.bottomLeft = 0,
  });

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
}
