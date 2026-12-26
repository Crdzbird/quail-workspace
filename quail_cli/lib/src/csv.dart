/// The rows of RFC 4180 [text]: fields split by commas, quoted fields may
/// hold commas, line breaks and doubled quotes; CR LF or LF end rows, and
/// blank lines are skipped.
List<List<String>> parseCsv(String text) {
  final rows = <List<String>>[];
  var row = <String>[];
  final field = StringBuffer();
  var quoted = false;
  var i = 0;
  void endField() {
    row.add(field.toString());
    field.clear();
  }

  void endRow() {
    endField();
    if (row.length > 1 || row.first.isNotEmpty) {
      rows.add(row);
    }
    row = <String>[];
  }

  while (i < text.length) {
    final c = text[i];
    if (quoted && c == '"' && i + 1 < text.length && text[i + 1] == '"') {
      field.write('"');
      i += 2;
      continue;
    }
    i++;
    if (c == '"' && (quoted || field.isEmpty)) {
      quoted = !quoted;
      continue;
    }
    if (!quoted && c == ',') {
      endField();
      continue;
    }
    if (!quoted && (c == '\n' || c == '\r')) {
      if (c == '\r' && i < text.length && text[i] == '\n') {
        i++;
      }
      endRow();
      continue;
    }
    field.write(c);
  }
  if (field.isNotEmpty || row.isNotEmpty) {
    endRow();
  }
  return rows;
}
