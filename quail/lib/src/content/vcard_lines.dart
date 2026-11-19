/// Largest number of properties read from a vCard (ADR 0012).
const int maxCardProperties = 256;

/// Largest property value read from a vCard or calendar (ADR 0012).
const int maxCardValue = 4096;

/// Unfolds (RFC 6350 section 3.2) and splits [text] into upper-case
/// property names (without parameters) and unescaped values. Returns null
/// when a limit is exceeded.
List<(String, String)>? cardLines(
  String text, {
  int limit = maxCardProperties,
}) {
  final unfolded = text.replaceAll(RegExp(r'\r?\n[ \t]'), '');
  final out = <(String, String)>[];
  for (final line in unfolded.split(RegExp(r'\r?\n'))) {
    final colon = line.indexOf(':');
    if (colon < 1) {
      continue;
    }
    final name = line.substring(0, colon).split(';').first.toUpperCase();
    final value = line.substring(colon + 1);
    if (out.length >= limit || value.length > maxCardValue) {
      return null;
    }
    out.add((name, unescapeCardText(value)));
  }
  return out;
}

/// Undoes RFC 6350 / RFC 5545 text escapes (`\\`, `\,`, `\;`, `\n`).
String unescapeCardText(String value) => value.replaceAllMapped(
  RegExp(r'\\([\\,;nN])'),
  (m) => m[1]!.toLowerCase() == 'n' ? '\n' : m[1]!,
);
