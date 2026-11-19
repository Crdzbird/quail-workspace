import 'dart:ffi';

/// Mirror of the C `qr_encode_options` struct.
final class EncodeOptionsStruct extends Struct {
  /// Size of the struct in bytes.
  @Uint32()
  external int structSize;

  /// 0 L, 1 M, 2 Q, 3 H.
  @Int32()
  external int ecc;

  /// Smallest version.
  @Int32()
  external int minVersion;

  /// Largest version.
  @Int32()
  external int maxVersion;

  /// Forced mask or -1.
  @Int32()
  external int mask;

  /// 1 to boost the level.
  @Int32()
  external int boostEcc;

  /// 0 auto, 1 always, 2 never.
  @Int32()
  external int eci;

  /// 1 for binary data.
  @Int32()
  external int binary;
}
