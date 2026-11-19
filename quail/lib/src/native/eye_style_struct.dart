import 'dart:ffi';

/// Mirror of the C `qr_eye_style` struct.
final class EyeStyleStruct extends Struct {
  /// Shape index.
  @Int32()
  external int shape;

  /// Corner radii in units.
  @Array(4)
  external Array<Int32> radii;

  /// 1 to mirror radii per finder.
  @Int32()
  external int mirror;
}
