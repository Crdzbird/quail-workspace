const String _formulaStart = '=+-@\t\r';

/// [value] as one CSV cell (RFC 4180): quoted when it holds a comma, quote
/// or line break, and prefixed with `'` when it starts like a spreadsheet
/// formula, so scanned text cannot run as one.
String csvCell(String value) {
  final safe = value.isNotEmpty && _formulaStart.contains(value[0])
      ? "'$value"
      : value;
  final quote = safe.contains(RegExp('[",\r\n]'));
  return quote ? '"${safe.replaceAll('"', '""')}"' : safe;
}
