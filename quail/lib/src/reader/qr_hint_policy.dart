import 'package:quail/src/api/keyed_value.dart';

/// Thresholds and debouncing of scan hints (R18). Defaults come from the
/// generated corpus (benchmarks/reader-m7.md).
final class QrHintPolicy with KeyedValue {
  /// Creates a policy.
  const factory({
    double minModulePixels,
    double targetModulePixels,
    double maxCodeShare,
    double maxPerspective,
    double minBrightness,
    double minContrast,
    double maxGlare,
    double minSharpness,
    int holdFrames,
  }) = QrHintPolicy._;

  const new _({
    this.minModulePixels = 3,
    this.targetModulePixels = 6,
    this.maxCodeShare = 0.9,
    this.maxPerspective = 1.08,
    this.minBrightness = 40,
    this.minContrast = 80,
    this.maxGlare = 0.002,
    this.minSharpness = 0.05,
    this.holdFrames = 3,
  });

  /// Modules smaller than this ask to come closer.
  final double minModulePixels;

  /// Module size a zoom suggestion aims for.
  final double targetModulePixels;

  /// A code side above this share of the shorter frame side asks to step
  /// back.
  final double maxCodeShare;

  /// Longest over shortest side above this asks to tilt less.
  final double maxPerspective;

  /// Mean luminance below this asks for light.
  final double minBrightness;

  /// Luminance spread below this asks for light.
  final double minContrast;

  /// Washed-out tile share above this asks to reduce glare.
  final double maxGlare;

  /// Normalised sharpness below this asks to hold steady.
  final double minSharpness;

  /// Frames a condition must hold before its hint shows.
  final int holdFrames;

  @override
  Object get valueKey => (
    minModulePixels,
    targetModulePixels,
    maxCodeShare,
    maxPerspective,
    minBrightness,
    minContrast,
    maxGlare,
    minSharpness,
    holdFrames,
  );
}
