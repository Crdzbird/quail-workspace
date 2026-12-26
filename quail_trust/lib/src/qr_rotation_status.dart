/// What checking a rotating code found (ADR 0055).
enum QrRotationStatus {
  /// From the current time window, or one next to it within the allowed
  /// clock skew.
  current,

  /// Genuine, but from an older window: a screenshot or a photo.
  expired,

  /// The tag does not match: changed or made without the secret.
  forged,

  /// Not a rotating code.
  notRotating,
}
