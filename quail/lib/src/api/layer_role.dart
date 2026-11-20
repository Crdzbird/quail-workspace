import 'package:quail/src/api/qr_geometry.dart';

/// Role of a path IR layer (ADR 0006).
enum LayerRole {
  /// Data, format, version and dark module (and timing when merged).
  data,

  /// Timing patterns styled separately.
  timing,

  /// Finder pattern frames.
  finderFrame,

  /// Finder pattern balls.
  finderBall,

  /// Alignment pattern frames.
  alignmentFrame,

  /// Alignment pattern balls.
  alignmentBall,

  /// Decoration outside the quiet zone.
  decoration,

  /// The silhouette outline (ADR 0021). Never filled as part of the code:
  /// [QrGeometry.outline] holds it and `QrGeometry.layers` never does.
  outline,
}
