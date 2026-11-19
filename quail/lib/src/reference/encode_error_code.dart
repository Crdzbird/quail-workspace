/// Why the encoder refused an input; mirrors the C++ `ErrorCode`.
enum EncodeErrorCode {
  /// An option is out of range.
  invalidArgument,

  /// The bytes are not strict UTF-8, or a string has an unpaired surrogate.
  invalidUtf8,

  /// The payload holds no data.
  emptyPayload,

  /// The payload does not fit any version in the allowed range.
  capacityExceeded,
}
