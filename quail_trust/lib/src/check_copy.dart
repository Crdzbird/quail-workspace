import 'package:quail/internal.dart';
import 'package:quail/quail.dart';
import 'package:quail_trust/src/copy_layout.dart';
import 'package:quail_trust/src/copy_score.dart';
import 'package:quail_trust/src/qr_copy_check.dart';

double _bilinear(FrameView f, double x, double y) {
  final (x0, y0) = ((x - 0.5).floorToDouble(), (y - 0.5).floorToDouble());
  final (fx, fy) = (x - 0.5 - x0, y - 0.5 - y0);
  double at(double dx, double dy) => lumaAround(f, x0 + dx, y0 + dy, 0);
  final top = at(0, 0) * (1 - fx) + at(1, 0) * fx;
  return top * (1 - fy) + (at(0, 1) * (1 - fx) + at(1, 1) * fx) * fy;
}

/// Tells an original print of a `copyProtect` code from a copy (ADR 0079):
/// reads the code in [photo], maps every patch cell centre through the
/// symbol's corners as print grading does (ADR 0062), samples it, and
/// correlates the samples with the pattern [secret] gives for the decoded
/// text. A score of at least [threshold] counts as an original; a code of
/// another version than its patch needs, or too long for one, scores 0.
/// [box] and [cellsPerModule] must match `copyProtect`'s.
///
/// The threshold is tuned on simulated prints, copies and cameras only;
/// real prints must set it before anyone relies on the verdict.
QrCopyCheck checkCopy(
  FrameView photo,
  List<int> secret, {
  double threshold = 0.95,
  int box = 7,
  int cellsPerModule = 4,
}) {
  final r = decodeFrame(
    photo,
    pipeline: QrReadPipeline.stillImage,
  ).results.firstOrNull;
  final text = r?.text;
  if (r == null || text == null) {
    return QrCopyCheck(
      text: null,
      score: 0,
      correlation: 0,
      threshold: threshold,
    );
  }
  final code = copyLayout(text, secret, box, cellsPerModule);
  if (code == null || r.info.version != code.code.version) {
    return QrCopyCheck(
      text: text,
      score: 0,
      correlation: 0,
      threshold: threshold,
    );
  }
  final n = code.code.size;
  final h = QrHomography.fromCorners(r.corners);
  final samples = <double>[];
  for (var j = 0; j < code.side; j++) {
    for (var i = 0; i < code.side; i++) {
      final p = h.map(
        (code.boxStart + (i + 0.5) / cellsPerModule) / n,
        (code.boxStart + (j + 0.5) / cellsPerModule) / n,
      );
      samples.add(_bilinear(photo, p.x, p.y));
    }
  }
  final expected = [for (final c in code.pattern) 1.0 - c];
  return QrCopyCheck(
    text: text,
    score: copyScore(samples, expected, code.side),
    correlation: plainCorrelation(samples, expected),
    threshold: threshold,
  );
}
