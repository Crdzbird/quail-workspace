import 'package:quail/src/diff/qr_proof_check.dart';
import 'package:quail/src/grading/photo_grid.dart';
import 'package:quail/src/reader/frame_decoder.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';
import 'package:quail/src/reference/qr_code.dart';

/// Compares a [photo] of a printed proof with the code it should show
/// (ADR 0089): it reads the code to find its corners, samples every
/// module centre through them with the print grading sampler (ADR
/// 0062), thresholds halfway between the light and dark levels, and
/// lists the modules whose colour differs from [expected].
QrProofCheck checkProof(FrameView photo, QrCode expected) {
  final read = decodeFrame(
    photo,
    pipeline: QrReadPipeline.stillImage,
  ).results.firstOrNull;
  if (read == null || !read.isValid) {
    return QrProofCheck(
      expected: expected,
      text: null,
      readable: false,
      mismatches: const [],
    );
  }
  final n = expected.size;
  final seen = darkModules(samplePhotoGrid(photo, read.corners, n));
  return QrProofCheck(
    expected: expected,
    text: read.text,
    readable: true,
    mismatches: [
      for (var i = 0; i < n * n; i++)
        if (seen[i] != (expected.modules[i] != 0)) (x: i % n, y: i ~/ n),
    ],
  );
}
