import 'dart:math' as math;

/// The One Euro filter (Casiez, Roussel and Vogel, CHI 2012): a low-pass
/// filter whose cutoff rises with speed, so slow jitter is smoothed and
/// fast motion is followed with little lag.
final class OneEuroFilter {
  /// Creates a filter.
  factory({double minCutoff, double beta, double derivativeCutoff}) =
      OneEuroFilter._;

  new _({this.minCutoff = 1, this.beta = 0.01, this.derivativeCutoff = 1});

  /// Cutoff in hertz at rest.
  final double minCutoff;

  /// How fast the cutoff grows with speed.
  final double beta;

  /// Cutoff for the speed estimate.
  final double derivativeCutoff;

  double? _x;
  double _dx = 0;
  double? _t;

  static double _alpha(double cutoff, double dt) {
    final tau = 1 / (2 * math.pi * cutoff);
    return 1 / (1 + tau / dt);
  }

  /// Filters [value] observed at [seconds].
  double filter(double value, double seconds) {
    final last = _x;
    final t = _t;
    _t = seconds;
    if (last == null || t == null || seconds <= t) {
      _x = value;
      return value;
    }
    final dt = seconds - t;
    final speed = (value - last) / dt;
    _dx += _alpha(derivativeCutoff, dt) * (speed - _dx);
    final cutoff = minCutoff + beta * _dx.abs();
    return _x = last + _alpha(cutoff, dt) * (value - last);
  }
}
