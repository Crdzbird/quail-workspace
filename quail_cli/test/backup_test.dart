import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:quail_cli/quail_cli.dart';
import 'package:test/test.dart';

Uint8List _chunk(String type, List<int> body) {
  final d = ByteData(8)
    ..setUint32(0, body.length)
    ..setUint32(4, 0);
  return Uint8List.fromList([
    ...d.buffer.asUint8List(0, 4),
    ...ascii.encode(type),
    ...body,
    ...d.buffer.asUint8List(4, 4),
  ]);
}

Uint8List _png(QrRaster r) {
  final raw = BytesBuilder();
  for (var y = 0; y < r.height; y++) {
    raw.addByte(1);
    for (var x = 0; x < r.width; x++) {
      final i = y * r.width + x;
      raw.addByte((r.gray[i] - (x > 0 ? r.gray[i - 1] : 0)) & 255);
    }
  }
  final head = ByteData(13)
    ..setUint32(0, r.width)
    ..setUint32(4, r.height)
    ..setUint8(8, 8);
  return Uint8List.fromList([
    137,
    80,
    78,
    71,
    13,
    10,
    26,
    10,
    ..._chunk('IHDR', head.buffer.asUint8List()),
    ..._chunk('IDAT', zlib.encode(raw.takeBytes())),
    ..._chunk('IEND', []),
  ]);
}

void main() {
  setUpAll(Quail.initialize);

  test('backup and restore through the commands, a page lost', () async {
    final dir = await Directory.systemTemp.createTemp('quail_backup');
    final file = Uint8List.fromList(List.generate(4000, (i) => i * 7 & 255));
    await File('${dir.path}/f.bin').writeAsBytes(file);
    final made = await runBackup([
      '${dir.path}/f.bin',
      '--out',
      '${dir.path}/b.pdf',
      '--codes',
      '${dir.path}/codes.txt',
      '--chunk',
      '200',
      '--rows',
      '2',
      '--group',
      '2',
    ]);
    expect(made, 0);
    final pdf = latin1.decode(await File('${dir.path}/b.pdf').readAsBytes());
    expect(pdf, contains('/Count 6'));
    expect(pdf, contains('/FlateDecode'));
    final lines = await File('${dir.path}/codes.txt').readAsLines();
    expect(lines, hasLength(32));
    await File('${dir.path}/some.txt').writeAsString(lines.skip(6).join('\n'));
    final out = '${dir.path}/back.bin';
    expect(await runRestore(['${dir.path}/some.txt', '--out', out]), 0);
    expect(await File(out).readAsBytes(), file);
    await File('${dir.path}/few.txt').writeAsString(lines.skip(12).join('\n'));
    expect(await runRestore(['${dir.path}/few.txt', '--out', out]), 1);
    await dir.delete(recursive: true);
  });

  test('codes read from a PNG scan', () async {
    final dir = await Directory.systemTemp.createTemp('quail_scan');
    final backup = QrPaperBackup.of(utf8.encode('A small note.' * 20));
    final raster = const QrRenderer()
        .geometry(backup.qrCode(0, 0))
        .rasterize(3);
    final frame = pngFrame(_png(raster));
    expect((frame.width, frame.height), (raster.width, raster.height));
    expect(frame.pixels, raster.gray);
    final scan = '${dir.path}/scan.png';
    await File(scan).writeAsBytes(_png(raster));
    final out = '${dir.path}/note.txt';
    expect(await runRestore([scan, '--out', out]), 0);
    expect(await File(out).readAsString(), 'A small note.' * 20);
    await dir.delete(recursive: true);
  });
}
