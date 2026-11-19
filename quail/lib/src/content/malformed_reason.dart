/// Why content of a known shape was rejected (ADR 0012).
enum MalformedReason {
  /// Longer than the format's limit.
  tooLarge,

  /// A required field is missing.
  missingField,

  /// A field has an invalid value.
  invalidField,

  /// The escaping or encoding is broken.
  badEncoding,
}
