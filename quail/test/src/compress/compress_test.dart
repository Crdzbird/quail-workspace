import 'dart:convert';

import 'package:quail/quail.dart';
import 'package:quail/src/compress/base41.dart';
import 'package:quail/src/compress/compressed_payload.dart';
import 'package:test/test.dart';

import 'corpus.dart';

const String _link = 'HTTPS://Q.EXAMPLE/';

void main() {
  test('every corpus payload round trips and shrinks', () {
    for (final text in compressCorpus) {
      final payload = compressPayload(text, link: _link);
      expect(payload, startsWith('${_link}QZ1.'));
      expect(expandPayload(payload), text);
      expect(packText(text).$2.length, lessThan(utf8.encode(text).length));
    }
  });

  test('the format is the same on every platform', () {
    expect(
      compressPayload(compressCorpus[7], link: _link),
      r'HTTPS://Q.EXAMPLE/QZ1.INY$3QDU39HPP*9YY0MBNDS3VAF:QW9FV9GGT5TZIZRSP',
    );
    expect(packText(compressCorpus[7]).$1, QrDictionary.wifi);
    expect(compressPayload('', link: ''), 'QZ1.00');
    expect(expandPayload('QZ1.00'), '');
  });

  test('accents, emoji, every byte and long text round trip', () {
    final long = List.generate(
      300,
      (i) => 'line $i of ${i * 7919 % 1000} words\n',
    ).join();
    for (final text in [
      'Caf\u00e9 cr\u00e8me br\u00fbl\u00e9e, \u6771\u4eac \u{1F426}',
      String.fromCharCodes(List.generate(128, (i) => i)),
      long,
      'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
    ]) {
      expect(expandPayload(compressPayload(text, link: '')), text);
    }
    expect(packText(long).$2.length, lessThan(long.length ~/ 3));
  });

  test('base 41 round trips every byte and refuses bad text', () {
    final bytes = [for (var i = 0; i < 256; i++) i, 255, 0, 7];
    final text = base41Encode(bytes);
    expect(text.length, 389);
    expect(RegExp(r'^[0-9A-Z$*+\-:]+$').hasMatch(text), isTrue);
    expect(base41Decode(text), bytes);
    expect(base41Decode(base41Encode([65535 ~/ 256, 255])), [255, 255]);
    for (final bad in ['A', 'ab0', ':::', '::', '0A.']) {
      expect(base41Decode(bad), isNull, reason: bad);
    }
  });

  test('payloads without compressed data are not expanded', () {
    for (final text in [
      'https://example.com/',
      'HTTPS://Q.EXAMPLE/QZ1.',
      'HTTPS://Q.EXAMPLE/QZ1.:::',
      'HTTPS://Q.EXAMPLE/XQZ1.00',
      'QZ1.70',
      'QZ1.0+UV1',
      'QZ1.00 and more',
    ]) {
      expect(expandPayload(text), isNull, reason: text);
    }
  });
}
