import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:quail/quail.dart';

/// The SHA-256 of a result's UTF-8 text, or of its raw bytes when it has
/// no text; labels store this instead of the payload.
String payloadHash(QrReadResult result) {
  final text = result.text;
  return sha256
      .convert(text == null ? result.rawBytes : utf8.encode(text))
      .toString();
}

/// Photo ids of `commons/manifest.tsv`, the payload hashes labeled for
/// each (without photos and labels that `commons/review.tsv` sets aside)
/// and the `photo hash` keys of codes only quail read, reviewed by eye.
(List<String>, Map<String, Set<String>>, Set<String>) loadCommons(String dir) {
  List<List<String>> rows(String name) => [
    for (final line in File('$dir/commons/$name').readAsLinesSync().skip(1))
      line.split('\t'),
  ];
  final review = rows('review.tsv');
  final excluded = {
    for (final r in review)
      if (r[2] == 'exclude') r[0],
  };
  final duplicates = {
    for (final r in review)
      if (r[2] == 'duplicate') '${r[0]} ${r[1]}',
  };
  final labels = <String, Set<String>>{};
  for (final r in rows('labels.tsv')) {
    if (excluded.contains(r[0]) || duplicates.contains('${r[0]} ${r[1]}')) {
      continue;
    }
    (labels[r[0]] ??= {}).add(r[1]);
  }
  final ids = [
    for (final r in rows('manifest.tsv'))
      if (!excluded.contains(r[0])) r[0],
  ];
  final extras = {
    for (final r in review)
      if (r[2] == 'extra') '${r[0]} ${r[1]}',
  };
  return (ids, labels, extras);
}
