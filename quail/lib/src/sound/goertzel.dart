import 'dart:math';

/// The power of [samples] at [hz] over [length] samples from [start], by
/// the Goertzel algorithm at [sampleRate]; a full-scale sine of amplitude
/// a exactly on the frequency gives about (a * length / 2)^2. Samples
/// outside the list count as silence.
double goertzel(
  List<double> samples,
  int start,
  int length,
  double hz,
  int sampleRate,
) {
  final coeff = 2 * cos(2 * pi * hz / sampleRate);
  var (s1, s2) = (0.0, 0.0);
  final end = start + length;
  for (var i = start < 0 ? 0 : start; i < end && i < samples.length; i++) {
    final s = samples[i] + coeff * s1 - s2;
    s2 = s1;
    s1 = s;
  }
  return s1 * s1 + s2 * s2 - coeff * s1 * s2;
}

/// The energy of [samples] over [length] samples from [start] times
/// length / 2: the Goertzel power a pure tone with all that energy would
/// have.
double toneScale(List<double> samples, int start, int length) {
  var e = 0.0;
  final end = start + length;
  for (var i = start < 0 ? 0 : start; i < end && i < samples.length; i++) {
    e += samples[i] * samples[i];
  }
  return e * length / 2;
}
