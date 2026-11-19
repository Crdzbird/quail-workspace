import 'package:quail/src/guard/guard_severity.dart';

/// What a guard finding is about (ADR 0012).
enum GuardCode {
  /// `javascript`, `data`, `file`, `intent`, `content`, `blob` or `vbscript`.
  dangerousScheme(GuardSeverity.danger),

  /// Plain `http`.
  insecureScheme(GuardSeverity.warning),

  /// A scheme outside the guard's allowlist.
  schemeNotAllowed(GuardSeverity.warning),

  /// `user@host` before the real host.
  userInfoInUrl(GuardSeverity.danger),

  /// The host is an IP address.
  ipAddressHost(GuardSeverity.warning),

  /// The host has punycode (`xn--`) labels.
  punycodeHost(GuardSeverity.warning),

  /// The host has non-ASCII characters.
  nonAsciiHost(GuardSeverity.warning),

  /// The host mixes Latin with Cyrillic or Greek letters (homograph).
  mixedScriptHost(GuardSeverity.danger),

  /// A known URL shortener hides the destination.
  urlShortener(GuardSeverity.info),

  /// The IBAN fails its ISO 13616 check digits.
  invalidIban(GuardSeverity.danger),

  /// The BIC does not have the ISO 9362 shape.
  invalidBic(GuardSeverity.warning),

  /// A crypto address fails its checksum.
  invalidAddressChecksum(GuardSeverity.danger),

  /// The address format has no checksum quail verifies yet.
  checksumNotVerified(GuardSeverity.info),

  /// An otpauth label names another issuer than its `issuer` parameter.
  issuerMismatch(GuardSeverity.warning),

  /// An open Wi-Fi network.
  openNetwork(GuardSeverity.info),

  /// WEP Wi-Fi security.
  weakWifiSecurity(GuardSeverity.warning),

  /// Content that broke its format's rules.
  malformedContent(GuardSeverity.warning),

  /// A result carried over from an earlier frame.
  staleContent(GuardSeverity.warning);

  new(this.severity);

  /// Default severity.
  final GuardSeverity severity;
}
