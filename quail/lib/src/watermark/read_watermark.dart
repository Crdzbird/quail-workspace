import 'dart:typed_data';

import 'package:quail/src/geometry/qr_homography.dart';
import 'package:quail/src/reader/frame_decoder.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';
import 'package:quail/src/watermark/crc16.dart';
import 'package:quail/src/watermark/watermark_code.dart';
import 'package:quail/src/watermark/watermark_luma.dart';
import 'package:quail/src/watermark/watermark_slots.dart';

List<int> _bytes(List<int> bits) => [
  for (var b = 0; b < bits.length ~/ 8; b++)
    bits.skip(8 * b).take(8).fold(0, (a, v) => a << 1 | v),
];

/// The watermark hidden in the code in [photo] (ADR 0078), or null when
/// the code does not read or carries none. The
/// code is read as any scanner reads it; its corners locate every module
/// through the homography; each dark data module gives the difference
/// between its two diagonal corner pairs, [notch] in from the corners;
/// the differences are summed per bit, and a message is accepted only
/// when its CRC-16 matches.
Uint8List? readWatermark(FrameView photo, {double notch = 0.2}) {
  final r = decodeFrame(
    photo,
    pipeline: QrReadPipeline.stillImage,
  ).results.firstOrNull;
  final version = r?.info.version;
  if (r == null || version == null) {
    return null;
  }
  final n = version * 4 + 17;
  final h = QrHomography.fromCorners(r.corners);
  double at(double mx, double my) {
    final p = h.map(mx / n, my / n);
    return lumaAt(photo, p.x, p.y);
  }

  final slots = watermarkSlots(version);
  final centres = [for (final (x, y, _) in slots) at(x + 0.5, y + 0.5)];
  final sorted = [...centres]..sort();
  final split =
      (sorted[sorted.length ~/ 20] + sorted[sorted.length * 19 ~/ 20]) / 2;
  final (a, b) = (notch / 2, 1 - notch / 2);
  final soft = [
    for (final (i, (x, y, w)) in slots.indexed)
      if (centres[i] < split)
        (
          i,
          (w == 0 ? 1 : -1) *
              (at(x + a, y + a) +
                  at(x + b, y + b) -
                  at(x + b, y + a) -
                  at(x + a, y + b)),
        ),
  ];
  for (
    var length = 1;
    (8 * length + 16) * watermarkRepeats <= soft.length;
    length++
  ) {
    final sums = List<double>.filled(8 * length + 16, 0);
    for (final (i, d) in soft) {
      sums[i % sums.length] += d;
    }
    final all = _bytes(sums.map((s) => s > 0 ? 0 : 1).toList());
    final message = all.sublist(0, length);
    if (crc16(message) == all[length] << 8 | all[length + 1]) {
      return Uint8List.fromList(message);
    }
  }
  return null;
}
