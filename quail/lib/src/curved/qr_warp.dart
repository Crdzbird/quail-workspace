/// A surface a code is printed on and the point it is seen from (ADR 0070).
///
/// View coordinates are millimetres on the plane through the code's centre
/// that faces the eye, x to the right and y down, as the viewer sees them.
/// Print coordinates are millimetres on the surface laid flat, from the
/// code's centre, x to the right and y down.
abstract interface class QrWarp {
  /// Whether straight lines of the view stay straight in print, so outlines
  /// need no extra points.
  bool get straight;

  /// The print point the eye sees through view point ([u], [v]), or null
  /// when that line of sight misses the surface.
  ({double x, double y})? toPrint(double u, double v);

  /// The view point where print point ([x], [y]) shows, or null when the
  /// surface hides it from the eye.
  ({double u, double v})? toView(double x, double y);
}
