/// A scalar C field type of the core's ABI (ADR 0023).
enum CType {
  /// `uint8_t`.
  u8(1),

  /// `int32_t`.
  i32(4),

  /// `uint32_t`.
  u32(4),

  /// `int64_t`.
  i64(8),

  /// `double`.
  f64(8),

  /// A pointer; its size depends on the target.
  pointer(0);

  new(this.bytes);

  /// Size in bytes, 0 for [pointer].
  final int bytes;

  /// Size and alignment in bytes on a target with [pointerSize].
  int size(int pointerSize) => this == pointer ? pointerSize : bytes;
}
