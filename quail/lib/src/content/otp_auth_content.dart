part of 'qr_content.dart';

/// A one-time password secret (`otpauth://`, Google Authenticator key URI
/// format). The secret is redacted in [toString] (ADR 0012).
final class OtpAuthContent extends QrContent {
  /// Creates an entry for [account] with a base32 [secret].
  const factory({
    required String account,
    required String secret,
    OtpType type,
    String? issuer,
    String? labelIssuer,
    String algorithm,
    int digits,
    int period,
    int? counter,
  }) = OtpAuthContent._;

  const new _({
    required this.account,
    required this.secret,
    this.type = OtpType.totp,
    this.issuer,
    this.labelIssuer,
    this.algorithm = 'SHA1',
    this.digits = 6,
    this.period = 30,
    this.counter,
  });

  /// Account name.
  final String account;

  /// Base32 secret.
  final String secret;

  /// TOTP or HOTP.
  final OtpType type;

  /// Issuer, if any.
  final String? issuer;

  /// Issuer written before `:` in the label, when it differs from
  /// [issuer] (a phishing signal reported by `ContentGuard`).
  final String? labelIssuer;

  /// `SHA1`, `SHA256` or `SHA512`.
  final String algorithm;

  /// Code length, 6 or 8.
  final int digits;

  /// TOTP step in seconds.
  final int period;

  /// HOTP counter.
  final int? counter;

  @override
  String toPayload() {
    final name = labelIssuer ?? issuer;
    final label = name == null
        ? Uri.encodeComponent(account)
        : '${Uri.encodeComponent(name)}:${Uri.encodeComponent(account)}';
    final params = {
      'secret': secret,
      'issuer': issuer,
      'algorithm': algorithm,
      'digits': '$digits',
      'period': type == OtpType.totp ? '$period' : null,
      'counter': type == OtpType.hotp ? '${counter ?? 0}' : null,
    };
    return 'otpauth://${type.name}/$label${_query(params)}';
  }

  @override
  String toString() => 'OtpAuthContent($issuer:$account, secret: redacted)';
}
