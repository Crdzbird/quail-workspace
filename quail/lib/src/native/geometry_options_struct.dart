import 'dart:ffi';

import 'package:quail/src/native/eye_style_struct.dart';
import 'package:quail/src/native/module_style_struct.dart';

/// Mirror of the C `qr_geometry_options` struct.
final class GeometryOptionsStruct extends Struct {
  /// Size of the struct in bytes.
  @Uint32()
  external int structSize;

  /// Quiet zone in modules.
  @Int32()
  external int quietZone;

  /// Data module style.
  external ModuleStyleStruct data;

  /// 1 to draw timing as data.
  @Int32()
  external int timingAsData;

  /// Timing module style.
  external ModuleStyleStruct timing;

  /// Finder frame style.
  external EyeStyleStruct finderFrame;

  /// Finder ball style.
  external EyeStyleStruct finderBall;

  /// Alignment frame style.
  external EyeStyleStruct alignmentFrame;

  /// Alignment ball style.
  external EyeStyleStruct alignmentBall;

  /// 0 square, 1 circle.
  @Int32()
  external int silhouette;

  /// Decoration seed.
  @Uint32()
  external int decorationSeed;

  /// Data modules to leave out, one byte per module.
  external Pointer<Uint8> hidden;

  /// Bytes in [hidden]: 0 or size * size.
  @Int32()
  external int hiddenLength;
}
