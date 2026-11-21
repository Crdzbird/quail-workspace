/// Why a style lies outside the safe envelope (ADR 0022), in the bit order
/// of `qr_envelope_check`.
enum QrEnvelopeViolation {
  /// A per-module data shape is drawn under 0.8 of a module, bars under
  /// 0.5, or chain links outside 0.6 to 0.8 (ADR 0025).
  dataShape,

  /// The timing pattern style is outside the envelope.
  timingShape,

  /// The finder frame is not square or rounded with radii up to 1.5
  /// modules, or the finder ball is not square, rounded or a circle.
  finderShape,

  /// An alignment frame or ball is drawn as data.
  alignmentShape,

  /// The quiet zone is under 2 modules.
  quietZone,

  /// The logo needs more than half of the error correction.
  logo,

  /// The worst contrast ratio is under 3.
  contrast,

  /// Modules are drawn under 3 device pixels.
  modulePixels,

  /// Light modules are drawn on a dark background.
  inverted,

  /// A brush's contrast cannot be measured, such as a shader.
  unmeasuredBrush,
}
