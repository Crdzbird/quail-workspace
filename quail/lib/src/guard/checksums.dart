const String _bech32 = 'qpzry9x8gf2tvdw0s3jn54khce6mua7l';
const List<int> _generator = [
  0x3b6a57b2,
  0x26508e6d,
  0x1ea119fa,
  0x3d4233dd,
  0x2a1462b3,
];

int _polymod(List<int> values) {
  var chk = 1;
  for (final v in values) {
    final top = chk >> 25;
    chk = ((chk & 0x1ffffff) << 5) ^ v;
    for (var i = 0; i < 5; i++) {
      if ((top >> i) & 1 == 1) {
        chk ^= _generator[i];
      }
    }
  }
  return chk;
}

/// Whether [address] is valid Bech32 (BIP 173) or Bech32m (BIP 350).
bool validBech32(String address) {
  if (address != address.toLowerCase() && address != address.toUpperCase()) {
    return false;
  }
  final a = address.toLowerCase();
  final split = a.lastIndexOf('1');
  if (split < 1 || split + 7 > a.length || a.length > 90) {
    return false;
  }
  final hrp = a.substring(0, split).codeUnits;
  final data = [
    for (final c in a.substring(split + 1).split('')) _bech32.indexOf(c),
  ];
  if (data.contains(-1) || hrp.any((c) => c < 33 || c > 126)) {
    return false;
  }
  final check = _polymod([
    for (final c in hrp) c >> 5,
    0,
    for (final c in hrp) c & 31,
    ...data,
  ]);
  return check == 1 || check == 0x2bc830a3;
}

/// Whether [iban] passes the ISO 13616 mod-97 check.
bool validIban(String iban) {
  final s = iban.replaceAll(' ', '').toUpperCase();
  if (!RegExp(r'^[A-Z]{2}\d{2}[A-Z0-9]{11,30}$').hasMatch(s)) {
    return false;
  }
  var remainder = 0;
  for (final c in (s.substring(4) + s.substring(0, 4)).codeUnits) {
    final digits = c >= 65 ? '${c - 55}' : String.fromCharCode(c);
    for (final d in digits.codeUnits) {
      remainder = (remainder * 10 + d - 48) % 97;
    }
  }
  return remainder == 1;
}

/// Whether [bic] has the ISO 9362 shape (8 or 11 characters).
bool validBic(String bic) =>
    RegExp(r'^[A-Z]{4}[A-Z]{2}[A-Z0-9]{2}([A-Z0-9]{3})?$').hasMatch(bic);
