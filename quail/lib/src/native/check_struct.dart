import 'dart:ffi';

/// Mirror of the C `qr_check` struct.
final class CheckStruct extends Struct {
  /// The measured value.
  @Int32()
  external int value;

  /// Where the check is ideal.
  @Int32()
  external int ideal;

  /// Where it starts to warn.
  @Int32()
  external int warn;

  /// Where it fails.
  @Int32()
  external int fail;

  /// The margin, 0 to 1000.
  @Int32()
  external int margin;
}
