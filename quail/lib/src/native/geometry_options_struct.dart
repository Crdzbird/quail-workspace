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

  /// 0 square, 1 circle, 2 rounded square, 3 squircle, 4 polygon.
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

  /// Rounded square radius (thousandths) or squircle exponent.
  @Int32()
  external int silhouetteParam;

  /// Polygon vertices, x, y pairs from 0 to 65536.
  external Pointer<Int32> silhouettePoints;

  /// Vertices in [silhouettePoints].
  @Int32()
  external int silhouettePointCount;

  /// 0 symbol, 1 quiet zone.
  @Int32()
  external int silhouetteFit;

  /// Empty modules around the outline.
  @Int32()
  external int outerPadding;
}
