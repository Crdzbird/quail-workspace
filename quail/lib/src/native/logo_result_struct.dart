import 'dart:ffi';

/// Mirror of the C `qr_logo_result` struct.
final class LogoResultStruct extends Struct {
  /// Size of the struct in bytes.
  @Uint32()
  external int structSize;

  /// 0 fits, 1 touches function patterns, 2 exceeds the budget.
  @Int32()
  external int verdict;

  /// Most codewords touched in one block.
  @Int32()
  external int worstAffected;

  /// Codewords allowed per block.
  @Int32()
  external int allowed;

  /// Largest width that fits, in units.
  @Int32()
  external int maxWidth;

  /// Height matching maxWidth, in units.
  @Int32()
  external int maxHeight;

  /// Alignment modules kept under the logo.
  @Int32()
  external int keptAlignment;
}
