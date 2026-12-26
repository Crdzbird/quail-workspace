import 'dart:math';
import 'dart:typed_data';

import 'package:quail/src/sound/sound_plan.dart';

void _tone(
  Float32List out,
  int start,
  int length,
  double hz,
  int rate,
  double amplitude,
) {
  final ramp = (rate * 0.002).round();
  for (var i = 0; i < length; i++) {
    final edge = i < ramp
        ? i / ramp
        : (length - 1 - i < ramp ? (length - 1 - i) / ramp : 1.0);
    final gain = 0.5 - 0.5 * cos(pi * edge);
    out[start + i] += amplitude * gain * sin(2 * pi * hz * i / rate);
  }
}

/// The samples of a sound twin carrying [frame] at [sampleRate] (ADR
/// 0090): the pilot, then one symbol per byte of [syncBytes] and [frame],
/// each two tones at once, the high four bits in one bank and the low
/// four in the other, then 50 ms of silence.
Float32List soundSamples(List<int> frame, int sampleRate) {
  final pilot = (pilotSeconds * sampleRate).round();
  final symbol = (symbolSeconds * sampleRate).round();
  final bytes = [...syncBytes, ...frame];
  final out = Float32List(
    pilot + bytes.length * symbol + (0.05 * sampleRate).round(),
  );
  _tone(out, 0, pilot, pilotHz, sampleRate, 0.7);
  for (var k = 0; k < bytes.length; k++) {
    final at = pilot + k * symbol;
    _tone(
      out,
      at,
      symbol,
      toneHz(bytes[k] >> 4, k, high: true),
      sampleRate,
      0.35,
    );
    _tone(
      out,
      at,
      symbol,
      toneHz(bytes[k] & 15, k, high: false),
      sampleRate,
      0.35,
    );
  }
  return out;
}
