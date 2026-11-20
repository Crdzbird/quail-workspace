import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:quail/src/reader/read_results.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';
import 'reader_support.dart';

Uint8List _buffer({required int sequenceSize}) {
  final b = BytesBuilder();
  void u32(int v) =>
      b.add((ByteData(4)..setUint32(0, v, Endian.little)).buffer.asUint8List());
  void field(List<int> bytes) {
    u32(bytes.length);
    b.add(bytes);
  }

  u32(0x31525251);
  u32(1);
  [0, 1, 1, 2, 500, 90, 4, 0, sequenceSize, 1].forEach(u32);
  for (var i = 0; i < 8; i++) {
    u32(i);
  }
  field(utf8.encode('QR Code'));
  field(utf8.encode(']Q2'));
  field(utf8.encode('seq'));
  field(utf8.encode('hi'));
  field(utf8.encode('hi'));
  field(utf8.encode('hi'));
  field(const []);
  return b.toBytes();
}

Future<void> main() async {
  await useCore();
  final frame = FrameView(pixels: Uint8List(0), width: 1, height: 1);

  test('structured append and ECI metadata parse from the buffer', () {
    final r = parseReadResults(_buffer(sequenceSize: 2), frame).single;
    expect(r.info.structuredAppend?.index, 1);
    expect(r.info.structuredAppend?.count, 2);
    expect(r.info.structuredAppend?.id, 'seq');
    expect((r.hasEci, r.text, r.info.orientation), (true, 'hi', 90));
    expect(r.info.unusedEcc, 0.5);
    expect(
      parseReadResults(
        _buffer(sequenceSize: -1),
        frame,
      ).single.info.structuredAppend,
      isNull,
    );
    expect(() => parseReadResults(Uint8List(3), frame), throwsFormatException);
    final trailing = Uint8List.fromList([..._buffer(sequenceSize: 0), 1]);
    expect(() => parseReadResults(trailing, frame), throwsFormatException);
  });

  test('points compare by value', () {
    expect(const QrPoint(1, 2), const QrPoint(1, 2));
    expect(const QrPoint(1, 2).hashCode, const QrPoint(1, 2).hashCode);
    expect(const QrPoint(1, 2).toString(), 'QrPoint(1, 2)');
  });

  test('scan streams surface decode errors and go on', () async {
    final reader = await QuailReader.spawn();
    final bad = FrameView(pixels: Uint8List(4), width: 40, height: 40);
    final events = <Object>[];
    final done = Completer<void>();
    reader
        .scan(Stream.fromIterable([bad]))
        .listen(events.add, onError: events.add, onDone: done.complete);
    await done.future;
    expect(events.single, isA<QuailException>());
    final inFlight = reader.decode(renderFrame('drain'));
    final failing = reader.decode(bad);
    await reader.close();
    expect((await inFlight).results.single.text, 'drain');
    await expectLater(failing, throwsA(isA<QuailException>()));
  });
}
