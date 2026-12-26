import 'package:meta/meta.dart';

/// Where a code fits on a picture (ADR 0053): a square in the picture's
/// pixels, how busy and how bright the picture is under it, and whether
/// the code needs a light plate behind it to read.
@immutable
final class QrPlacement {
  /// Creates a placement.
  const factory({
    required double left,
    required double top,
    required double side,
    required double busyness,
    required double brightness,
    required double minimumSide,
  }) = QrPlacement._;

  const new _({
    required this.left,
    required this.top,
    required this.side,
    required this.busyness,
    required this.brightness,
    required this.minimumSide,
  });

  /// Left edge in picture pixels.
  final double left;

  /// Top edge in picture pixels.
  final double top;

  /// Side in picture pixels, quiet zone included.
  final double side;

  /// Mean local contrast under the square, 0 flat to 1 noise.
  final double busyness;

  /// Mean brightness under the square, 0 black to 1 white.
  final double brightness;

  /// The smallest side that reads, in picture pixels.
  final double minimumSide;

  /// Whether the spot is too busy or too dark for dark modules on it; put
  /// the code on a light plate then.
  bool get needsPlate => busyness > 0.04 || brightness < 0.7;
}
