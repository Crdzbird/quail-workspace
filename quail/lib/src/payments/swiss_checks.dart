const List<int> _carry = [0, 9, 4, 6, 8, 2, 7, 1, 3, 5];

int _mod97(String rearranged) {
  var rest = 0;
  for (final c in rearranged.toUpperCase().codeUnits) {
    final v = c >= 65 ? c - 55 : c - 48;
    rest = (v > 9 ? rest * 100 + v : rest * 10 + v) % 97;
  }
  return rest;
}

bool _alnum(String s) => RegExp(r'^[A-Za-z0-9]+$').hasMatch(s);

/// Whether [iban] has a valid ISO 13616 check (mod 97), spaces ignored.
bool ibanValid(String iban) {
  final s = iban.replaceAll(' ', '');
  return s.length >= 15 &&
      s.length <= 34 &&
      _alnum(s) &&
      _mod97(s.substring(4) + s.substring(0, 4)) == 1;
}

/// Whether [reference] is a 27 digit QR reference with a valid recursive
/// mod 10 check digit (Swiss QR-bill `QRR`), spaces ignored.
bool qrrValid(String reference) {
  final s = reference.replaceAll(' ', '');
  if (!RegExp(r'^\d{27}$').hasMatch(s)) {
    return false;
  }
  var carry = 0;
  for (final c in s.substring(0, 26).codeUnits) {
    carry = _carry[(carry + c - 48) % 10];
  }
  return (10 - carry) % 10 == s.codeUnitAt(26) - 48;
}

/// Whether [reference] is an ISO 11649 creditor reference (`RF` and two
/// check digits, Swiss QR-bill `SCOR`), spaces ignored.
bool scorValid(String reference) {
  final s = reference.replaceAll(' ', '');
  return s.length >= 5 &&
      s.length <= 25 &&
      s.toUpperCase().startsWith('RF') &&
      _alnum(s) &&
      _mod97(s.substring(4) + s.substring(0, 4)) == 1;
}
