import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scene/logo_fit.dart';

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

/// Fits a share logo (`QrLogo.share`): from the version of [first]
/// upward, and at each version from the requested level up to H when
/// [autoRaiseEcc], the first code where [logo] fits at its share wins.
/// When none does, the logo shrinks on the code where it came closest.
LogoFit fitShare(
  String data,
  EncodeOptions options,
  QrCode first,
  QrLogo logo, {
  required bool autoRaiseEcc,
}) {
  final verdict = solveLogo(first, logo).verdict;
  final top = autoRaiseEcc ? EccLevel.high.index : options.ecc.index;
  var best = (code: first, ratio: -1.0);
  for (var v = first.version; v <= options.maxVersion; v++) {
    for (var level = options.ecc.index; level <= top; level++) {
      final code = _encode(data, options, EccLevel.values[level], v);
      if (code == null) {
        continue;
      }
      final placed = logo.forSymbol(code.size);
      final solution = solveLogo(code, placed);
      if (solution.fits) {
        return (
          code: code,
          placed: placed,
          solution: solution,
          verdict: verdict,
        );
      }
      final ratio = solution.maxWidth / placed.width;
      best = ratio > best.ratio ? (code: code, ratio: ratio) : best;
    }
  }
  final code = best.code;
  final full = logo.forSymbol(code.size);
  final placed = full.resized(
    full.width * best.ratio,
    full.height * best.ratio,
  );
  final solution = best.ratio > 0 ? solveLogo(code, placed) : null;
  return solution != null && solution.fits
      ? (code: code, placed: placed, solution: solution, verdict: verdict)
      : (code: code, placed: null, solution: null, verdict: verdict);
}
