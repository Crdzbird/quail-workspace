/// How the reader turns pixels into dark and light (zxing-cpp v3.2.2).
enum QrBinarizer {
  /// Local average threshold; the default and the most robust.
  localAverage,

  /// One histogram threshold for the whole image.
  globalHistogram,

  /// A fixed threshold at 127.
  fixedThreshold,

  /// Any non-zero value is light; for already binary images.
  boolCast,
}
