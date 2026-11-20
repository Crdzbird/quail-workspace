import 'dart:ffi';

/// Mirror of the C `qr_envelope_input` struct.
final class EnvelopeInputStruct extends Struct {
  /// Size of the struct in bytes.
  @Uint32()
  external int structSize;

  /// 0 no logo, 1 within budget, 2 any other logo.
  @Int32()
  external int logo;

  /// Worst contrast ratio times 1000, 0 when unknown.
  @Int32()
  external int contrastMilli;

  /// Device pixels per module times 1000, 0 when unknown.
  @Int32()
  external int modulePixelsMilli;

  /// 1 for light modules on a dark background.
  @Int32()
  external int inverted;

  /// 1 for a brush whose contrast cannot be measured.
  @Int32()
  external int unmeasured;
}
