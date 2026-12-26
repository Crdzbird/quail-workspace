import 'dart:math';
import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:quail/src/sound/stretch.dart';

/// A simulated recording of a sound in a room (ADR 0090), to test how a
/// sound twin survives: played [speed] times too fast, started [delay]
/// seconds into the recording, with [echoes] reflections of random sign
/// spread over [reverb] seconds and fading by 60 dB over that time, and
/// white noise [snr] decibels below the sound's power. Reproducible for
/// a [seed].
@immutable
final class QrSoundRoom {
  /// Creates a room.
  const factory({
    double speed,
    double delay,
    int echoes,
    double reverb,
    double? snr,
    int seed,
  }) = QrSoundRoom._;

  const new _({
    this.speed = 1,
    this.delay = 0,
    this.echoes = 0,
    this.reverb = 0.3,
    this.snr,
    this.seed = 1,
  });

  /// Playback speed; 1.03 is 3% fast, higher in pitch and shorter.
  final double speed;

  /// Seconds of recording before the sound starts.
  final double delay;

  /// Reflections added.
  final int echoes;

  /// Seconds over which reflections fade by 60 dB.
  final double reverb;

  /// Noise power below the sound's, in decibels; null for none.
  final double? snr;

  /// Seed of the reflections and the noise.
  final int seed;

  /// What a microphone in this room records of [samples] at
  /// [sampleRate].
  Float32List record(Float32List samples, int sampleRate) {
    final random = Random(seed);
    final played = speed == 1 ? samples : stretch(samples, speed);
    final lead = (delay * sampleRate).round();
    final tail = (reverb * sampleRate).round();
    final out = Float32List(lead + played.length + tail)..setAll(lead, played);
    for (var e = 0; e < echoes; e++) {
      final t = 0.004 + random.nextDouble() * (reverb - 0.004);
      final gain = (random.nextBool() ? 0.6 : -0.6) * pow(10, -3 * t / reverb);
      final at = lead + (t * sampleRate).round();
      for (var i = 0; i < played.length; i++) {
        out[at + i] += gain * played[i];
      }
    }
    final noise = snr;
    if (noise == null) {
      return out;
    }
    var power = 0.0;
    for (final s in played) {
      power += s * s;
    }
    final sigma = sqrt(power / played.length / pow(10, noise / 10));
    for (var i = 0; i < out.length; i += 2) {
      final r = sqrt(-2 * log(1 - random.nextDouble()));
      final a = 2 * pi * random.nextDouble();
      out[i] += sigma * r * cos(a);
      out[i + 1 < out.length ? i + 1 : i] += sigma * r * sin(a);
    }
    return out;
  }
}
