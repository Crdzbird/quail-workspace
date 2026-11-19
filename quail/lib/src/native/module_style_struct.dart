import 'dart:ffi';

/// Mirror of the C `qr_module_style` struct.
final class ModuleStyleStruct extends Struct {
  /// Shape index.
  @Int32()
  external int shape;

  /// Size in units.
  @Int32()
  external int scale;

  /// Corner radius in units.
  @Int32()
  external int radius;
}
