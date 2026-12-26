import 'dart:convert';
import 'dart:typed_data';

/// A minimal PDF 1.4 file builder (ADR 0051, ADR 0058): numbered
/// objects, optional uncompressed streams, a cross-reference table and a
/// trailer.
final class PdfObjects {
  /// Creates an empty file.
  factory() = PdfObjects._;

  new _();

  final List<Uint8List> _bodies = [];

  /// The number the next added object gets.
  int get next => _bodies.length + 1;

  /// Adds an object with [dictionary] and, when given, [stream] bytes;
  /// returns its number.
  int add(String dictionary, [Uint8List? stream]) {
    final b = BytesBuilder(copy: false);
    if (stream == null) {
      b.add(latin1.encode(dictionary));
    }
    if (stream != null) {
      final open = dictionary.substring(0, dictionary.length - 2);
      b
        ..add(latin1.encode('$open /Length ${stream.length} >>\nstream\n'))
        ..add(stream)
        ..add(latin1.encode('\nendstream'));
    }
    _bodies.add(b.toBytes());
    return _bodies.length;
  }

  /// The file, with object [root] as the catalog and [info] as metadata.
  Uint8List build(int root, int info) {
    final out = BytesBuilder(copy: false)
      ..add(latin1.encode('%PDF-1.4\n%\xe2\xe3\xcf\xd3\n'));
    final offsets = <int>[];
    for (var i = 0; i < _bodies.length; i++) {
      offsets.add(out.length);
      out
        ..add(latin1.encode('${i + 1} 0 obj\n'))
        ..add(_bodies[i])
        ..add(latin1.encode('\nendobj\n'));
    }
    final xref = out.length;
    final table = StringBuffer('xref\n0 ${_bodies.length + 1}\n')
      ..write('0000000000 65535 f \n');
    for (final o in offsets) {
      table.write('${o.toString().padLeft(10, '0')} 00000 n \n');
    }
    table.write(
      'trailer\n<< /Size ${_bodies.length + 1} /Root $root 0 R '
      '/Info $info 0 R >>\nstartxref\n$xref\n%%EOF\n',
    );
    out.add(latin1.encode(table.toString()));
    return out.toBytes();
  }
}

/// [text] as a PDF text string: UTF-16BE hex with a byte order mark.
String pdfText(String text) {
  final hex = StringBuffer('<FEFF');
  for (final unit in text.codeUnits) {
    hex.write(unit.toRadixString(16).padLeft(4, '0').toUpperCase());
  }
  return '$hex>';
}
