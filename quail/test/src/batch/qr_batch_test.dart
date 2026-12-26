import 'dart:convert';
import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

QrReadResult _code(String text) => QrReadResult(
  text: text,
  textValid: true,
  charsetGuessed: false,
  rawBytes: Uint8List.fromList(utf8.encode(text)),
  eciBytes: Uint8List(0),
  hasEci: false,
  info: const QrSymbolInfo(
    formatName: 'QR Code',
    format: QrFormat.qrCode,
    symbologyId: ']Q1',
    version: 1,
    ecc: null,
    mask: 0,
    unusedEcc: 1,
    orientation: 0,
    mirrored: false,
    inverted: false,
    readerInit: false,
    contentType: QrContentType.text,
  ),
  corners: const [],
  error: QrReadError.none,
  errorMessage: '',
  frameId: 0,
);

const String _tail =
    'QR Code,1,2027-01-01T00:00:00.000Z,2027-01-01T00:00:00.000Z';

void main() {
  test('repeats are counted, not listed twice', () {
    var t = DateTime.utc(2027, 1, 15, 10);
    final batch = QrBatch(clock: () => t);
    expect(batch.add(_code('A-1')), isTrue);
    t = t.add(const Duration(minutes: 1));
    expect(batch.add(_code('B-2')), isTrue);
    t = t.add(const Duration(minutes: 1));
    expect(batch.add(_code('A-1')), isFalse);
    expect(batch.length, 2);
    final a = batch.entries.first;
    expect((a.text, a.count, a.format), ('A-1', 2, 'QR Code'));
    expect(a.lastSeen.difference(a.firstSeen), const Duration(minutes: 2));
    batch.remove(a.key);
    expect(batch.entries.single.text, 'B-2');
    batch.clear();
    expect(batch.length, 0);
  });

  test('CSV quotes what needs it and defuses formulas', () {
    final batch = QrBatch(clock: () => DateTime.utc(2027))
      ..add(_code('plain'))
      ..add(_code('a,b "c"'))
      ..add(_code('=HYPERLINK("http://x")'))
      ..add(_code('line\nbreak'));
    expect(batch.toCsv().split('\r\n'), [
      'text,format,count,first_seen,last_seen',
      'plain,$_tail',
      '"a,b ""c""",$_tail',
      '"\'=HYPERLINK(""http://x"")",$_tail',
      '"line\nbreak",$_tail',
    ]);
  });
}
