import 'dart:typed_data';

/// [samples] read at [rate] samples per output sample, by linear
/// interpolation: a rate of 1.03 plays them 3% faster and shorter.
Float32List stretch(List<double> samples, double rate) {
  final out = Float32List((samples.length - 1) ~/ rate);
  for (var i = 0; i < out.length; i++) {
    final t = i * rate;
    final k = t.floor();
    final f = t - k;
    out[i] = samples[k] * (1 - f) + samples[k + 1] * f;
  }
  return out;
}
