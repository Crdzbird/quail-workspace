/// A path command of the path IR (ADR 0006).
enum PathVerb {
  /// Starts a subpath; one point.
  move(1),

  /// Straight line; one point.
  line(1),

  /// Quadratic curve; control and end point.
  quad(2),

  /// Cubic curve; two controls and end point.
  cubic(3),

  /// Closes the subpath; no points.
  close(0);

  new(this.pointCount);

  /// Points this verb consumes.
  final int pointCount;
}
