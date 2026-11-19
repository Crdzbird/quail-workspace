import 'dart:ffi';

/// Mirror of the C `qr_encode_info` struct.
final class EncodeInfoStruct extends Struct {
  /// Size of the struct in bytes.
  @Uint32()
  external int structSize;

  /// Version on success.
  @Int32()
  external int version;

  /// Level on success, 0 L to 3 H.
  @Int32()
  external int ecc;

  /// Mask on success.
  @Int32()
  external int mask;

  /// Side length in modules.
  @Int32()
  external int size;

  /// Bits needed, on capacity errors.
  @Int32()
  external int requiredBits;

  /// Bits available, on capacity errors.
  @Int32()
  external int capacityBits;
}
