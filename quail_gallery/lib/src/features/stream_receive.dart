import 'dart:math';
import 'dart:typed_data';

import 'package:quail_flutter/quail_flutter.dart';

/// Reads rendered frames of [stream] as a camera would, losing about
/// [loss] of them, until the file is whole; says how it went.
String receiveStream(QrDataStream stream, Uint8List file, double loss) {
  final random = Random(4);
  final receiver = QrStreamReceiver();
  var shown = 0;
  var lost = 0;
  Uint8List? out;
  while (out == null && shown < 10 * stream.blocks) {
    final code = stream.code(shown++);
    if (random.nextDouble() < loss) {
      lost++;
      continue;
    }
    final raster = const QrRenderer().geometry(code).rasterize(3);
    final frame = FrameView(
      pixels: raster.gray,
      width: raster.width,
      height: raster.height,
    );
    for (final r in decodeFrame(frame).results) {
      out ??= receiver.add(r);
    }
  }
  final same = out != null && out.length == file.length;
  final identical =
      same &&
      [for (var i = 0; i < file.length; i++) out[i] == file[i]].every((e) => e);
  return '${file.length} bytes in ${stream.blocks} blocks: $shown frames '
      'shown, $lost lost, ${receiver.progress?.frames} read; the file is '
      '${identical ? 'identical' : 'not complete'}';
}
