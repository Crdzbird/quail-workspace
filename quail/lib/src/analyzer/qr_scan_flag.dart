/// Risks the analyzer reports without scoring them (ADR 0022).
enum QrScanFlag {
  /// The measured quiet zone is under the four modules of ISO/IEC 18004.
  quietZoneBelowIso,

  /// Data modules are hidden under a logo.
  hiddenModules,

  /// The code has a silhouette outline.
  outline,

  /// The silhouette outline is concave (a heart, a star).
  concaveOutline,

  /// Light modules are drawn on a dark background.
  inverted,

  /// A brush's contrast cannot be measured, such as a shader.
  unmeasuredBrush,
}
