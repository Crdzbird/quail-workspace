import 'dart:typed_data';

import 'package:quail/src/reader/frame_decoder.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';

/// Reads the [n] by [n] modules [dark] (row by row) as a clean code: draws
/// them 4 pixels each with a quiet zone of 4 modules and decodes the
/// picture with quail's reader (ADR 0077). Null when it does not decode.
String? readModules(List<bool> dark, int n) {
  const scale = 4;
  final width = (n + 8) * scale;
  final px = Uint8List(width * width)..fillRange(0, width * width, 255);
  for (var y = 0; y < n; y++) {
    for (var x = 0; x < n; x++) {
      if (!dark[y * n + x]) {
        continue;
      }
      for (var j = 0; j < scale; j++) {
        final row = ((y + 4) * scale + j) * width + (x + 4) * scale;
        px.fillRange(row, row + scale, 0);
      }
    }
  }
  final frame = FrameView(pixels: px, width: width, height: width);
  return decodeFrame(
    frame,
    pipeline: QrReadPipeline.thorough,
  ).results.firstOrNull?.text;
}
