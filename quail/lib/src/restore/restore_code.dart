import 'package:quail/src/grading/photo_grid.dart';
import 'package:quail/src/reader/frame_decoder.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_format.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';
import 'package:quail/src/reference/qr_code.dart';
import 'package:quail/src/restore/qr_restoration.dart';
import 'package:quail/src/restore/restore_candidates.dart';

List<({int x, int y})> _differences(QrCode code, List<bool> seen) => [
  for (var i = 0; i < seen.length; i++)
    if (seen[i] != (code.modules[i] != 0))
      (x: i % code.size, y: i ~/ code.size),
];

/// Rebuilds a clean, exact replacement for the damaged code in [photo]
/// (ADR 0087): it reads the code, re-encodes the payload at the read
/// version, level and mask in each way `restoreCandidates` lists,
/// samples every module of the photo through the symbol's corners as
/// `gradePrint` does (ADR 0062), and keeps the encoding that differs from
/// the photo in the fewest modules. Null when no QR code reads or no
/// encoding fits.
QrRestoration? restoreCode(FrameView photo) {
  final read = decodeFrame(
    photo,
    pipeline: QrReadPipeline.stillImage,
  ).results.firstOrNull;
  if (read == null ||
      !read.isValid ||
      read.info.format != QrFormat.qrCode ||
      read.info.mirrored) {
    return null;
  }
  final candidates = restoreCandidates(read);
  if (candidates.isEmpty) {
    return null;
  }
  final n = candidates.first.size;
  final seen = darkModules(samplePhotoGrid(photo, read.corners, n));
  var best = candidates.first;
  var bestDiff = _differences(best, seen);
  for (final c in candidates.skip(1)) {
    final diff = _differences(c, seen);
    best = diff.length < bestDiff.length ? c : best;
    bestDiff = diff.length < bestDiff.length ? diff : bestDiff;
  }
  return QrRestoration(
    code: best,
    text: read.text,
    damaged: bestDiff,
    tried: candidates.length,
  );
}
