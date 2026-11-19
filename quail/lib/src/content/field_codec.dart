/// Escapes [value] for `KEY:value;` payloads (Wi-Fi and MeCard, ZXing
/// conventions): a backslash goes before `\`, `;`, `,`, `:` and `"`.
String escapeField(String value) =>
    value.replaceAllMapped(RegExp(r'[\\;,:"]'), (m) => '\\${m[0]}');

/// Splits a `KEY:value;KEY:value;;` body into fields, honouring backslash
/// escapes. Returns null for a dangling escape.
Map<String, List<String>>? splitFields(String body) {
  final fields = <String, List<String>>{};
  final current = StringBuffer();
  var escaped = false;
  void flush() {
    final text = current.toString();
    current.clear();
    final colon = _unescapedColon(text);
    if (colon < 1) {
      return;
    }
    final key = text.substring(0, colon).toUpperCase();
    (fields[key] ??= []).add(_unescape(text.substring(colon + 1)));
  }

  for (final unit in body.split('')) {
    if (escaped) {
      current.write('\\$unit');
      escaped = false;
      continue;
    }
    if (unit == r'\') {
      escaped = true;
      continue;
    }
    if (unit == ';') {
      flush();
      continue;
    }
    current.write(unit);
  }
  if (escaped) {
    return null;
  }
  flush();
  return fields;
}

int _unescapedColon(String text) {
  for (var i = 0; i < text.length; i++) {
    if (text[i] == r'\') {
      i++;
      continue;
    }
    if (text[i] == ':') {
      return i;
    }
  }
  return -1;
}

String _unescape(String text) =>
    text.replaceAllMapped(RegExp(r'\\(.)'), (m) => m[1]!);
