import 'package:quail/src/reference/codewords.dart';
import 'package:quail/src/reference/ecc_level.dart';
import 'package:quail/src/reference/format_info.dart';
import 'package:quail/src/reference/function_patterns.dart';
import 'package:quail/src/reference/matrix_builder.dart';
import 'package:quail/src/reference/penalty.dart';
import 'package:quail/src/reference/placement.dart';
import 'package:quail/src/reference/qr_symbol.dart';
import 'package:quail/src/reference/segment.dart';

int _chooseMask(MatrixBuilder m, EccLevel ecc) {
  var best = 0;
  var bestScore = 0;
  for (var mask = 0; mask < 8; mask++) {
    applyMask(m, mask);
    drawFormat(m, ecc, mask);
    final score = penalty(m);
    if (mask == 0 || score < bestScore) {
      best = mask;
      bestScore = score;
    }
    applyMask(m, mask);
  }
  return best;
}

/// Builds the symbol for [segments] at a fixed [version] and [ecc]; a
/// negative [forcedMask] chooses the mask by penalty (ADR 0005 rule 6).
QrSymbol buildSymbol(
  List<Segment> segments,
  int version,
  EccLevel ecc,
  int forcedMask,
) {
  final data = dataCodewords(segments, version, ecc);
  final m = functionPatterns(version);
  placeCodewords(m, interleavedCodewords(data, version, ecc));
  final mask = forcedMask >= 0 ? forcedMask : _chooseMask(m, ecc);
  applyMask(m, mask);
  drawFormat(m, ecc, mask);
  return QrSymbol(version: version, ecc: ecc, mask: mask, modules: m.dark);
}
