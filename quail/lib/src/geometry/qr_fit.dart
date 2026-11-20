/// How a preview fills its view (mirrors Flutter's `BoxFit` without
/// depending on Flutter).
enum QrFit {
  /// Whole image visible, letterboxed.
  contain,

  /// View filled, image cropped.
  cover,

  /// Stretched to the view in both directions.
  fill,
}
