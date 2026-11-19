import 'dart:ffi';

/// Mirror of the C `qr_rgba` struct.
final class RgbaStruct extends Struct {
  /// Red.
  @Uint8()
  external int r;

  /// Green.
  @Uint8()
  external int g;

  /// Blue.
  @Uint8()
  external int b;

  /// Alpha.
  @Uint8()
  external int a;
}
