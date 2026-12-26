import 'dart:typed_data';

import 'package:quail_flutter/quail_flutter.dart';

/// Reads every rendered code of [backup] except those on page [lost] and
/// restores the file; says how it went against [file].
String restoreBackup(QrPaperBackup backup, Uint8List file, int lost) {
  final restorer = QrBackupRestorer();
  Uint8List? out;
  var read = 0;
  for (var p = backup.pages - 1; p >= 0; p--) {
    for (var s = 0; s < backup.layout.codesOn(p) && p != lost; s++) {
      final raster = const QrRenderer()
          .geometry(backup.qrCode(p, s))
          .rasterize(2);
      final frame = FrameView(
        pixels: raster.gray,
        width: raster.width,
        height: raster.height,
      );
      for (final r in decodeFrame(frame).results) {
        read++;
        out ??= restorer.add(r);
      }
    }
  }
  final same =
      out != null &&
      out.length == file.length &&
      [for (var i = 0; i < file.length; i++) out[i] == file[i]].every((e) => e);
  return 'page ${lost + 1} lost; $read codes read backwards; the '
      '${file.length}-byte file is ${same ? 'identical' : 'not restored'}';
}
