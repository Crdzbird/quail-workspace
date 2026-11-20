/// A source that can focus on a point.
abstract interface class FocusControl {
  /// Focuses at ([x], [y]) in the upright preview, each from 0 (left or
  /// top) to 1 (right or bottom).
  Future<void> focusAt(double x, double y);
}
