/// Why a scanned link deserves a second look before opening (ADR 0046).
enum QrLinkRisk {
  /// Runs script or opens local data: `javascript:`, `data:`, `file:`,
  /// `vbscript:` or `blob:`.
  scriptScheme,

  /// Not encrypted: `http:` rather than `https:`.
  notHttps,

  /// A user name before the host, as in `https://bank.com@evil.example`,
  /// which makes the real host hard to see.
  userInfo,

  /// A raw IP address instead of a name.
  ipAddress,

  /// A punycode (`xn--`) or non-ASCII host, which can imitate another name
  /// with look-alike letters.
  lookAlikeHost,

  /// A port other than 80 and 443.
  unusualPort,
}
