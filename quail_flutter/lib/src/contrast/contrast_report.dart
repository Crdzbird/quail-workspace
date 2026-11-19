/// The contrast guard's measurement (R4).
final class QrContrastReport {
  /// Creates a report.
  const factory({
    required double ratio,
    required double threshold,
    double veil,
  }) = QrContrastReport._;

  const new _({required this.ratio, required this.threshold, this.veil = 0});

  /// Worst WCAG contrast ratio between dark and light modules (1 to 21).
  final double ratio;

  /// The ratio the guard asks for.
  final double threshold;

  /// Opacity of the white veil the guard laid over an image background to
  /// reach [threshold], 0 when none was needed or allowed.
  final double veil;

  /// Whether [ratio] meets [threshold].
  bool get ok => ratio >= threshold;
}
