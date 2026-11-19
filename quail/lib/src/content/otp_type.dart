/// One-time password kinds in an `otpauth` URI.
enum OtpType {
  /// Time based (RFC 6238).
  totp,

  /// Counter based (RFC 4226).
  hotp,
}
