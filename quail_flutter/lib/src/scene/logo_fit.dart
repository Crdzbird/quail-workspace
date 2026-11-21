import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scene/share_fit.dart';

/// The encoded code and the logo that fits it, if any.
typedef LogoFit = ({
  QrCode code,
  QrLogo? placed,
  QrLogoSolution? solution,
  LogoVerdict? verdict,
});

EncodeOptions _withEcc(EncodeOptions o, EccLevel ecc) => EncodeOptions(
  ecc: ecc,
  minVersion: o.minVersion,
  maxVersion: o.maxVersion,
  mask: o.mask,
  boostEcc: o.boostEcc,
  eci: o.eci,
);

/// Encodes [data] and fits [logo]: raises the level while it does not fit
/// (when [autoRaiseEcc]), then shrinks it to the largest safe size, and
/// drops it when nothing fits. A share logo grows the code instead
/// (`fitShare`). `verdict` is the first answer.
LogoFit fitLogo(
  String data,
  EncodeOptions options,
  QrLogo? logo, {
  required bool autoRaiseEcc,
}) {
  var code = QrEncoder(options: options).encode(data);
  if (logo == null) {
    return (code: code, placed: null, solution: null, verdict: null);
  }
  if (logo.share != null) {
    return fitShare(data, options, code, logo, autoRaiseEcc: autoRaiseEcc);
  }
  var solution = solveLogo(code, logo);
  final verdict = solution.verdict;
  var level = code.ecc.index;
  while (!solution.fits && autoRaiseEcc && level < EccLevel.high.index) {
    level++;
    code = QrEncoder(options: _withEcc(options, EccLevel.values[level]))
        .encode(data);
    solution = solveLogo(code, logo);
  }
  var placed = logo;
  if (!solution.fits && solution.maxWidth > 0) {
    placed = logo.resized(solution.maxWidth, solution.maxHeight);
    solution = solveLogo(code, placed);
  }
  if (!solution.fits) {
    return (code: code, placed: null, solution: null, verdict: verdict);
  }
  return (code: code, placed: placed, solution: solution, verdict: verdict);
}
