/// Image quality of a frame (R18, ADR 0018).
final class QrFrameQuality {
  /// Creates a measurement.
  const factory({
    required double sharpness,
    required double contrast,
    required double brightness,
    required double glare,
  }) = QrFrameQuality._;

  const new _({
    required this.sharpness,
    required this.contrast,
    required this.brightness,
    required this.glare,
  });

  /// Mean squared Laplacian over the squared contrast; low means blur.
  final double sharpness;

  /// Spread between the 5th and 95th luminance percentiles (0 to 255).
  final double contrast;

  /// Mean luminance (0 to 255).
  final double brightness;

  /// Share of 16-pixel tiles with a mean of 245 or more (0 to 1).
  final double glare;
}
