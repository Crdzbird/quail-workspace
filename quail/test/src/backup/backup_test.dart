import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';
import 'backup_helpers.dart';

List<List<int>> _scan(QrPaperBackup backup, int page) {
  final codes = [
    for (var s = 0; s < backup.layout.codesOn(page); s++)
      const QrRenderer().geometry(backup.qrCode(page, s)).rasterize(2),
  ];
  final cell = codes.first.width;
  final width = 2 * cell;
  final pixels = Uint8List(width * width)..fillRange(0, width * width, 255);
  for (var i = 0; i < codes.length; i++) {
    final (ox, oy) = (i % 2 * cell, i ~/ 2 * cell);
    for (var y = 0; y < cell; y++) {
      final row = (oy + y) * width + ox;
      pixels.setRange(row, row + cell, codes[i].gray, y * cell);
    }
  }
  final frame = FrameView(pixels: pixels, width: width, height: width);
  return [
    for (final r in decodeFrame(
      frame,
      pipeline: QrReadPipeline.stillImage,
    ).results)
      r.rawBytes,
  ];
}

void main() {
  setUpAll(useCore);
  final data = testFile(1500, 3);
  final backup = QrPaperBackup.of(
    data,
    chunkSize: 120,
    perPage: 4,
    groupPages: 2,
  );

  test('the layout spreads the file over data and parity pages', () {
    final l = backup.layout;
    expect((l.chunks, l.dataPages, l.groups, l.pages), (13, 4, 2, 6));
    final parity = [
      for (var p = 0; p < 6; p++)
        if (l.isParity(p)) p,
    ];
    expect(parity, [2, 5]);
    expect([for (var p = 0; p < 6; p++) l.codesOn(p)], [4, 4, 4, 4, 1, 4]);
    expect(QrBackupCode.headerBytes, 28);
  });

  test('pages rendered and read back restore the file', () {
    final restorer = QrBackupRestorer();
    final read = [for (var p = 0; p < backup.pages; p++) ..._scan(backup, p)];
    expect(read, hasLength(21));
    expect(restore(read, restorer), data);
    expect(restorer.rejected, 0);
    final versions = {
      for (var s = 0; s < 4; s++) backup.qrCode(5, s).version,
      backup.qrCode(0, 0).version,
    };
    expect(versions, hasLength(1));
  });
}
