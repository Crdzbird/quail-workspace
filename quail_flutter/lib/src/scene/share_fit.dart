import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scene/logo_fit.dart';
import 'package:quail_flutter/src/scene/share_shrink.dart';

/// The smallest share of the requested size a logo may shrink to so that
/// no alignment pattern sits under it (ADR 0031).
const double cleanShrink = 0.85;

QrCode? _encode(String data, EncodeOptions o, EccLevel ecc, int version) {
  try {
    final code = QrEncoder(
      options: EncodeOptions(
        ecc: ecc,
        minVersion: version,
        maxVersion: o.maxVersion,
        mask: o.mask,
        boostEcc: o.boostEcc,
        eci: o.eci,
      ),
    ).encode(data);
    return code.version == version ? code : null;
  } on EncodeException {
    return null;
  }
}

LogoFit? _shrunk(QrCode code, QrLogo placed, double max, LogoVerdict v) {
  final logo = shrinkOnGrid(placed, max, code.size);
  final solution = solveLogo(code, logo);
  return solution.fits
      ? (code: code, placed: logo, solution: solution, verdict: v)
      : null;
}

/// Fits a share logo (`QrLogo.share`): from the version of [first]
/// upward, and at each version from the requested level up to H when
/// [autoRaiseEcc], the first code where [logo] fits at its share wins.
/// A fit with an alignment pattern under the logo gives way to a smaller
/// code where the logo, shrunk to at least [cleanShrink] of its size,
/// covers none, or to one up to two versions larger where it fits whole.
/// When nothing fits, the logo shrinks on the code where it came closest.
LogoFit fitShare(
  String data,
  EncodeOptions options,
  QrCode first,
  QrLogo logo, {
  required bool autoRaiseEcc,
}) {
  final verdict = solveLogo(first, logo).verdict;
  final top = autoRaiseEcc ? EccLevel.high.index : options.ecc.index;
  var best = (code: first, ratio: -1.0, width: 0.0);
  var clean = (fit: null as LogoFit?, ratio: 0.0);
  LogoFit? crowded;
  for (var v = first.version; v <= options.maxVersion; v++) {
    if (crowded != null && v > crowded.code.version + 2) {
      break;
    }
    for (var level = options.ecc.index; level <= top; level++) {
      final code = _encode(data, options, EccLevel.values[level], v);
      if (code == null) {
        continue;
      }
      final placed = logo.forSymbol(code.size);
      final solution = solveLogo(code, placed);
      final whole = (
        code: code,
        placed: placed,
        solution: solution,
        verdict: verdict,
      );
      if (solution.fits && solution.keptAlignment == 0) {
        return whole;
      }
      crowded ??= solution.fits ? whole : null;
      final ratio = solution.maxWidth / placed.width;
      if (!solution.fits && ratio > best.ratio) {
        best = (code: code, ratio: ratio, width: solution.maxWidth);
      }
      final shrunk = solution.fits || crowded != null || ratio < cleanShrink
          ? null
          : _shrunk(code, placed, solution.maxWidth, verdict);
      if (shrunk != null &&
          shrunk.solution!.keptAlignment == 0 &&
          ratio > clean.ratio) {
        clean = (fit: shrunk, ratio: ratio);
      }
    }
  }
  final fallback = best.ratio > 0
      ? _shrunk(best.code, logo.forSymbol(best.code.size), best.width, verdict)
      : null;
  return crowded == null
      ? fallback ??
            (code: best.code, placed: null, solution: null, verdict: verdict)
      : clean.fit ?? crowded;
}
