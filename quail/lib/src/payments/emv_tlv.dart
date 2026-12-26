/// One EMV field: a two digit id and its value.
typedef EmvField = (int id, String value);

/// The fields of [text], each a two digit id, a two digit length and the
/// value, or null when [text] is not well formed.
List<EmvField>? readTlv(String text) {
  final fields = <EmvField>[];
  var i = 0;
  while (i < text.length) {
    if (i + 4 > text.length) {
      return null;
    }
    final id = int.tryParse(text.substring(i, i + 2));
    final length = int.tryParse(text.substring(i + 2, i + 4));
    if (id == null || length == null || i + 4 + length > text.length) {
      return null;
    }
    fields.add((id, text.substring(i + 4, i + 4 + length)));
    i += 4 + length;
  }
  return fields;
}

String _two(int n) => n.toString().padLeft(2, '0');

/// [fields] written as EMV id, length and value triples.
String writeTlv(List<EmvField> fields) =>
    [for (final (id, value) in fields) '${_two(id)}${_two(value.length)}$value']
        .join();

/// The value of the first field with [id] in [fields], or null.
String? fieldOf(List<EmvField> fields, int id) {
  for (final (i, v) in fields) {
    if (i == id) {
      return v;
    }
  }
  return null;
}
