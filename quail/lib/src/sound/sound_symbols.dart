import 'package:quail/src/sound/goertzel.dart';
import 'package:quail/src/sound/sound_plan.dart';

int _strongest(
  List<double> y,
  int at,
  int n,
  int fs,
  int symbol, {
  required bool high,
}) {
  var (best, power) = (0, -1.0);
  for (var k = 0; k < 16; k++) {
    final p = goertzel(y, at, n, toneHz(k, symbol, high: high), fs);
    (best, power) = p > power ? (k, p) : (best, power);
  }
  return best;
}

/// The byte of symbol number [symbol], starting at sample [at] of [y] at
/// [fs]: the strongest tone of each of its banks in the symbol's
/// analysis window (ADR 0090).
int readSymbol(List<double> y, int at, int symbol, int fs) {
  final from = at + (windowSeconds * fs).round();
  final n = (fs / toneStepHz).round();
  return _strongest(y, from, n, fs, symbol, high: true) << 4 |
      _strongest(y, from, n, fs, symbol, high: false);
}

double _match(List<double> y, int at, int fs) {
  final symbol = (symbolSeconds * fs).round();
  final n = (fs / toneStepHz).round();
  var score = 0.0;
  for (var j = 0; j < syncBytes.length; j++) {
    final from = at + j * symbol + (windowSeconds * fs).round();
    final scale = toneScale(y, from, n);
    final b = syncBytes[j];
    score += scale <= 1e-12
        ? 0
        : (goertzel(y, from, n, toneHz(b >> 4, j, high: true), fs) +
                  goertzel(y, from, n, toneHz(b & 15, j, high: false), fs)) /
              scale;
  }
  return score / syncBytes.length;
}

/// Where the sync symbols start in [y] at [fs], searched within two
/// symbols of [expected]: the middle of the offsets that match at least
/// 90% as well as the best, since an echo favours late offsets; null
/// when the sync does not stand out (ADR 0090).
int? findSync(List<double> y, int expected, int fs) {
  final w = (symbolSeconds * fs).round();
  final scores = [
    for (var o = expected - 2 * w; o <= expected + 2 * w; o += 4)
      _match(y, o, fs),
  ];
  var best = 0;
  for (var i = 1; i < scores.length; i++) {
    best = scores[i] > scores[best] ? i : best;
  }
  var (lo, hi) = (best, best);
  while (lo > 0 && scores[lo - 1] >= 0.9 * scores[best]) {
    lo--;
  }
  while (hi < scores.length - 1 && scores[hi + 1] >= 0.9 * scores[best]) {
    hi++;
  }
  return scores[best] > 0.05 ? expected - 2 * w + (lo + hi) * 2 : null;
}
