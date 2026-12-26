import 'package:quail/src/sound/goertzel.dart';
import 'package:quail/src/sound/sound_plan.dart';

double _best(
  List<double> x,
  int at,
  int n,
  int fs,
  double from,
  double step,
  int probes,
  List<double> into,
) {
  var (best, power) = (from, -1.0);
  for (var j = 0; j < probes; j++) {
    final r = from + j * step;
    final p = goertzel(x, at, n, pilotHz * r, fs);
    (best, power) = p > power ? (r, p) : (best, power);
  }
  into[0] = power;
  return best;
}

/// Where the pilot of a sound twin starts in recording [x] at [fs], in
/// samples, and the speed it was played at, from 0.94 to 1.06, measured
/// from the pilot's pitch in steps of 0.005%; null when no pilot is heard
/// (ADR 0090).
({int start, double speed})? findPilot(List<double> x, int fs) {
  final w = (symbolSeconds * fs).round();
  final hop = w ~/ 2;
  final power = [0.0];
  var (runStart, run, bestStart, bestRun) = (0, 0, 0, 0);
  for (var i = 0; i * hop + w <= x.length; i++) {
    final scale = toneScale(x, i * hop, w);
    _best(x, i * hop, w, fs, 0.94, 0.01, 13, power);
    final heard = scale > 1e-9 && power[0] / scale > 0.1;
    (runStart, run) = heard ? (run == 0 ? i : runStart, run + 1) : (0, 0);
    (bestStart, bestRun) = run > bestRun
        ? (runStart, run)
        : (bestStart, bestRun);
  }
  if (bestRun * hop < pilotSeconds * fs / 2) {
    return null;
  }
  final from = bestStart * hop + w;
  final span = (bestRun - 1) * hop - w;
  final n = span < 0.15 * fs ? span : (0.15 * fs).round();
  final coarse = _best(x, from, n, fs, 0.94, 0.0005, 241, power);
  final speed = _best(x, from, n, fs, coarse - 0.0005, 0.00005, 21, power);
  return (start: bestStart * hop + w ~/ 2, speed: speed);
}
