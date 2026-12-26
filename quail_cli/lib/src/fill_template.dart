final RegExp _field = RegExp(r'\{([A-Za-z0-9_ -]+?)(?::(\d+))?\}');

/// [template] with `{column}` replaced by [row]'s value of that column and
/// `{n}` by [number]; `{n:4}` pads the number to 4 digits. Unknown fields
/// stay as written.
String fillTemplate(String template, Map<String, String> row, int number) =>
    template.replaceAllMapped(_field, (m) {
      final name = m.group(1)!;
      final width = int.tryParse(m.group(2) ?? '') ?? 0;
      if (name == 'n') {
        return '$number'.padLeft(width, '0');
      }
      return row[name] ?? m.group(0)!;
    });
