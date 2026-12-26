import 'package:quail/src/analyzer/qr_analyzer.dart';
import 'package:quail/src/analyzer/qr_safe_envelope.dart';
import 'package:quail/src/analyzer/style_copy.dart';
import 'package:quail/src/api/module_shape.dart';
import 'package:quail/src/api/qr_geometry.dart';
import 'package:quail/src/api/qr_renderer.dart';
import 'package:quail/src/api/qr_style.dart';
import 'package:quail/src/api/style_types.dart';
import 'package:quail/src/eco/ink_coverage.dart';
import 'package:quail/src/eco/qr_eco_code.dart';
import 'package:quail/src/reader/frame_decoder.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reference/qr_code.dart';

typedef _Judged = ({QrStyle style, QrGeometry geometry, double ink, int score});

bool _reads(QrGeometry geometry, String text) => [2, 4].every((ppm) {
  final r = geometry.rasterize(ppm);
  final frame = FrameView(pixels: r.gray, width: r.width, height: r.height);
  return decodeFrame(frame).results.any((x) => x.isValid && x.text == text);
});

/// The look of [code] (which holds [text]) that uses the least ink while
/// it stays safe (ADR 0065). Every module shape of [shapes] is tried at
/// every scale from 1 down to 0.3 in steps of 0.05, on [style] with its
/// pattern dropped and its eyes kept. A candidate counts only when it is
/// inside the safe envelope and the analyzer's score is at least
/// [minScore] (60 keeps every check 100 points past its warning
/// threshold). Candidates are taken from the least ink up until one reads
/// back with quail's reader at 2 and 4 pixels per module; when none does,
/// [style] itself is returned with `reads` saying whether it read.
QrEcoCode ecoCode(
  QrCode code,
  String text, {
  QrStyle style = const QrStyle(),
  int minScore = 60,
  List<ModuleShape> shapes = ModuleShape.values,
}) {
  final classic = const QrRenderer().geometry(code);
  final classicInk = inkCoverage(classic, code.size);
  final judged = <_Judged>[];
  for (final shape in shapes) {
    for (var twentieth = 20; twentieth >= 6; twentieth--) {
      final data = ModuleStyle(
        shape: shape,
        scale: twentieth / 20,
        radius: style.data.radius,
      );
      final s = restyle(style, data: data, noPattern: true);
      if (QrSafeEnvelope(code: code).check(s).isNotEmpty) {
        continue;
      }
      final g = QrRenderer(style: s).geometry(code);
      final score = QrAnalyzer(style: s).analyze(code, geometry: g).score;
      if (score >= minScore) {
        judged.add((
          style: s,
          geometry: g,
          ink: inkCoverage(g, code.size),
          score: score,
        ));
      }
    }
  }
  judged.sort(
    (a, b) => a.ink == b.ink ? b.score - a.score : a.ink.compareTo(b.ink),
  );
  for (final j in judged) {
    if (_reads(j.geometry, text)) {
      return QrEcoCode(
        style: j.style,
        ink: j.ink,
        classicInk: classicInk,
        score: j.score,
        reads: true,
      );
    }
  }
  final own = QrRenderer(style: style).geometry(code);
  return QrEcoCode(
    style: style,
    ink: inkCoverage(own, code.size),
    classicInk: classicInk,
    score: QrAnalyzer(style: style).analyze(code, geometry: own).score,
    reads: _reads(own, text),
  );
}
