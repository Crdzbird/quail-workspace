import 'package:quail/src/geometry/one_euro_filter.dart';
import 'package:quail/src/reader/qr_point.dart';

/// Smooths a code's corners across frames with one One Euro filter per
/// coordinate (R17). Off by default in the scanner; use it for overlays.
final class CornerSmoother {
  /// Creates a smoother.
  factory({double minCutoff, double beta}) = CornerSmoother._;

  new _({this.minCutoff = 1, this.beta = 0.01});

  /// Cutoff in hertz at rest.
  final double minCutoff;

  /// Cutoff growth with speed.
  final double beta;

  late final List<OneEuroFilter> _filters = [
    for (var i = 0; i < 8; i++) OneEuroFilter(minCutoff: minCutoff, beta: beta),
  ];

  /// Smoothed [corners] seen at [time].
  List<({double x, double y})> smooth(List<QrPoint> corners, Duration time) {
    final s = time.inMicroseconds / 1e6;
    return [
      for (var i = 0; i < 4; i++)
        (
          x: _filters[2 * i].filter(corners[i].x.toDouble(), s),
          y: _filters[2 * i + 1].filter(corners[i].y.toDouble(), s),
        ),
    ];
  }
}
