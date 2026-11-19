part of 'qr_content.dart';

/// Wi-Fi credentials (`WIFI:` ZXing convention). The password is
/// redacted in [toString] (ADR 0012).
final class WifiContent extends QrContent {
  /// Creates credentials for [ssid].
  const factory(
    String ssid, {
    WifiSecurity security,
    String? password,
    bool hidden,
  }) = WifiContent._;

  const new _(
    this.ssid, {
    this.security = WifiSecurity.wpa,
    this.password,
    this.hidden = false,
  });

  /// Network name.
  final String ssid;

  /// Authentication.
  final WifiSecurity security;

  /// Password, null for open networks.
  final String? password;

  /// Whether the network does not broadcast its name.
  final bool hidden;

  @override
  String toPayload() {
    final pass = password;
    final p = security == WifiSecurity.none || pass == null
        ? ''
        : 'P:${escapeField(pass)};';
    final h = hidden ? 'H:true;' : '';
    return 'WIFI:T:${security.code};S:${escapeField(ssid)};$p$h;';
  }

  @override
  String toString() =>
      'WifiContent($ssid, ${security.name}, password: '
      '${password == null ? 'none' : 'redacted'})';
}
