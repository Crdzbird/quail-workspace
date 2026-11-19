import 'dart:ffi';

/// Mirror of the C `qr_read_options` struct.
final class ReadOptionsStruct extends Struct {
  /// Size of the struct in bytes.
  @Uint32()
  external int structSize;

  /// Format bits.
  @Int32()
  external int formats;

  /// 1 to try harder.
  @Int32()
  external int tryHarder;

  /// 1 to try rotations.
  @Int32()
  external int tryRotate;

  /// 1 to try inverted images.
  @Int32()
  external int tryInvert;

  /// 1 to try downscaled images.
  @Int32()
  external int tryDownscale;

  /// 1 for a clean, unrotated single symbol.
  @Int32()
  external int isPure;

  /// 1 to return symbols found but not decoded.
  @Int32()
  external int returnErrors;

  /// Binarizer index.
  @Int32()
  external int binarizer;

  /// Downscale threshold.
  @Int32()
  external int downscaleThreshold;

  /// Downscale factor.
  @Int32()
  external int downscaleFactor;

  /// Most symbols to return.
  @Int32()
  external int maxSymbols;

  /// 1 to run the second chance.
  @Int32()
  external int secondChance;

  /// Optional hidden-module hint.
  external Pointer<Uint8> hintHidden;

  /// Bytes at [hintHidden].
  @Int64()
  external int hintHiddenLength;
}
