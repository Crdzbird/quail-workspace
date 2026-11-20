import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:quail/src/native/rgba_struct.dart';

/// Mirror of the C `qr_export_options` struct.
final class ExportOptionsStruct extends Struct {
  /// Size of the struct in bytes.
  @Uint32()
  external int structSize;

  /// Fill per layer role.
  @Array(8)
  external Array<RgbaStruct> fills;

  /// Background colour.
  external RgbaStruct background;

  /// Background corner radius in units.
  @Int32()
  external int backgroundRadius;

  /// SVG width in pixels.
  @Int32()
  external int widthPx;

  /// PDF module size in points.
  @Int32()
  external int modulePoints;

  /// UTF-8 title.
  external Pointer<Utf8> title;

  /// Title length in bytes.
  @Int32()
  external int titleLength;

  /// UTF-8 description.
  external Pointer<Utf8> description;

  /// Description length in bytes.
  @Int32()
  external int descriptionLength;

  /// 0 outline, 1 rectangle.
  @Int32()
  external int backgroundShape;
}
