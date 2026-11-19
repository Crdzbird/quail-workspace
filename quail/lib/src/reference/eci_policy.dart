/// When text gets an ECI 26 (UTF-8) header (ADR 0005 rule 3).
enum EciPolicy {
  /// Only when the text contains a non-ASCII character.
  auto,

  /// Always.
  always,

  /// Never.
  never,
}
