/// Wi-Fi authentication in a `WIFI:` payload (ZXing convention `T:`).
enum WifiSecurity {
  /// An open network (`nopass`).
  none('nopass'),

  /// WEP.
  wep('WEP'),

  /// WPA or WPA2 personal.
  wpa('WPA'),

  /// WPA3 personal (`SAE`; unverified against the Wi-Fi Alliance text).
  sae('SAE');

  new(this.code);

  /// The `T:` value.
  final String code;
}
