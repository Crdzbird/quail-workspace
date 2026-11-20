/// Guidance for the person scanning (R18).
enum ScanHint {
  /// The code is too small: come closer (or zoom).
  moveCloser,

  /// The code fills the frame: step back.
  moveBack,

  /// The frame is blurry.
  holdSteady,

  /// The scene is too dark or flat.
  moreLight,

  /// A reflection washes out the code.
  reduceGlare,

  /// The code is seen at a steep angle.
  tiltLess,

  /// Close and still blurry: the lens may not focus this close.
  tryOtherLens,
}
