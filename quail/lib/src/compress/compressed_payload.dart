import 'dart:convert';

import 'package:quail/src/compress/base41.dart';
import 'package:quail/src/compress/lz_pack.dart';
import 'package:quail/src/compress/lz_unpack.dart';
import 'package:quail/src/compress/qr_dictionary.dart';
import 'package:quail/src/compress/varint.dart';

/// Marks the start of compressed data in a payload (ADR 0068).
const String compressedTag = 'QZ1.';

/// Largest expanded size accepted, in bytes.
const int maxExpandedBytes = 16384;

final RegExp _tail = RegExp(r'(?:^|[/#?=&])QZ1\.([0-9A-Z$*+\-:]+)$');

/// The smallest packing of [text]: the dictionary it used and the bytes,
/// a header of length and dictionary then the range coded data.
(QrDictionary, List<int>) packText(String text) {
  final data = utf8.encode(text);
  (QrDictionary, List<int>)? best;
  for (final d in QrDictionary.values) {
    final packed = [
      ...varint(data.length * 8 + d.index),
      ...lzPack(data, utf8.encode(d.phrases)),
    ];
    best = best == null || packed.length < best.$2.length ? (d, packed) : best;
  }
  return best!;
}

/// [text] compressed with the best built-in dictionary and appended to
/// [link] after `QZ1.` (ADR 0068). Other scanners open [link], which
/// carries the data; quail's reader expands it with [expandPayload].
/// [link] should end in `/`, `#`, `?`, `=` or `&`, or be empty.
String compressPayload(String text, {required String link}) =>
    '$link$compressedTag${base41Encode(packText(text).$2)}';

/// The text compressed in [payload], or null when it holds none.
String? expandPayload(String payload) {
  final m = _tail.firstMatch(payload);
  final bytes = m == null ? null : base41Decode(m.group(1)!);
  final header = bytes == null ? null : readVarint(bytes);
  if (bytes == null || header == null) {
    return null;
  }
  final (value, used) = header;
  final length = value ~/ 8;
  if (value % 8 >= QrDictionary.values.length || length > maxExpandedBytes) {
    return null;
  }
  final dictionary = utf8.encode(QrDictionary.values[value % 8].phrases);
  final data = lzUnpack(bytes.sublist(used), dictionary, length);
  try {
    return data == null ? null : utf8.decode(data);
  } on FormatException {
    return null;
  }
}
