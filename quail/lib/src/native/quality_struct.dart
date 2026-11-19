import 'dart:ffi';

/// Mirror of the C `qr_quality` struct.
final class QualityStruct extends Struct {
  /// Size of the struct in bytes.
  @Uint32()
  external int structSize;

  /// Normalised sharpness.
  @Double()
  external double sharpness;

  /// Luminance percentile spread.
  @Double()
  external double contrast;

  /// Mean luminance.
  @Double()
  external double brightness;

  /// Share of washed-out tiles.
  @Double()
  external double glare;
}
