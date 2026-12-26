import 'dart:convert';

/// The signature scheme tag in payloads.
const String sigTag = 'qs1';

/// Base64url without padding.
String b64(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');

/// Bytes of unpadded base64url [text], or null when it is not valid.
List<int>? unb64(String text) {
  try {
    return base64Url.decode(base64Url.normalize(text));
  } on FormatException {
    return null;
  }
}

/// The bytes signed for [payload] by the key [keyId].
List<int> signedMessage(String keyId, String payload) =>
    utf8.encode('quail-sig-v1\n$keyId\n$payload');

/// [payload] with its signature: a `#qs1.` fragment for a web link with no
/// fragment, else a last line.
String attach(String payload, String keyId, String signature) {
  final web = RegExp('^https?://', caseSensitive: false).hasMatch(payload);
  final join = web && !payload.contains('#') ? '#' : '\n';
  return '$payload$join$sigTag.$keyId.$signature';
}

final RegExp _tail = RegExp(
  r'[#\n]qs1\.([A-Za-z0-9_-]{8})\.([A-Za-z0-9_-]{86})$',
);

/// The payload, key id and signature of a signed [text], or null when it
/// carries no signature.
(String payload, String keyId, String signature)? detach(String text) {
  final m = _tail.firstMatch(text);
  if (m == null) {
    return null;
  }
  return (text.substring(0, m.start), m.group(1)!, m.group(2)!);
}
