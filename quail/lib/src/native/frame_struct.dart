import 'dart:ffi';

/// Mirror of the C `qr_frame` struct.
final class FrameStruct extends Struct {
  /// Size of the struct in bytes.
  @Uint32()
  external int structSize;

  /// First byte of the first row.
  external Pointer<Uint8> pixels;

  /// Bytes readable at [pixels].
  @Int64()
  external int length;

  /// Width in pixels.
  @Int32()
  external int width;

  /// Height in pixels.
  @Int32()
  external int height;

  /// Bytes from one row to the next.
  @Int32()
  external int rowStride;

  /// 0 gray8, 1 RGBA8888, 2 BGRA8888.
  @Int32()
  external int format;

  /// 0, 90, 180 or 270.
  @Int32()
  external int rotation;

  /// Crop left in pixels.
  @Int32()
  external int cropLeft;

  /// Crop top in pixels.
  @Int32()
  external int cropTop;

  /// Crop width, 0 for the whole frame.
  @Int32()
  external int cropWidth;

  /// Crop height, 0 for the whole frame.
  @Int32()
  external int cropHeight;
}
