import 'dart:typed_data';

import 'package:quail/src/sound/sound_frame.dart';
import 'package:quail/src/sound/sound_plan.dart';
import 'package:quail/src/sound/sound_samples.dart';
import 'package:quail/src/sound/sound_wav.dart';

/// A code's payload as a short sound, for when a camera cannot read the
/// code or for people who cannot see it (ADR 0090). A 200 ms pilot tone
/// at 1 kHz, then 20 ms symbols of two tones at once, one of 16 tones
/// 100 Hz apart for a byte's high four bits and one for its low four,
/// from four banks between 1.5 and 7.8 kHz that alternate from symbol to
/// symbol: eight sync bytes, a two-byte header with its own Reed-Solomon
/// bytes, then the payload, a CRC-16 and Reed-Solomon bytes. Play [wav]
/// with any audio player; read a recording with `readSoundTwin`.
final class QrSoundTwin {
  /// The sound of [payload], 1 to [maxBytes] bytes, at [sampleRate] with
  /// [parity] error correction bytes, even; by default enough to correct
  /// about one byte in four, and at least 8.
  factory of(List<int> payload, {int sampleRate = 44100, int? parity}) {
    final p = parity ?? defaultParity(payload.length);
    if (payload.isEmpty ||
        p < 2 ||
        p.isOdd ||
        payload.length + 2 + p > 255 ||
        sampleRate < 12000) {
      throw ArgumentError('No sound twin for ${payload.length} bytes.');
    }
    final frame = soundFrame(payload, p);
    return QrSoundTwin._(
      Uint8List.fromList(payload),
      soundSamples(frame, sampleRate),
      sampleRate,
      p,
    );
  }

  new _(this.payload, this.samples, this.sampleRate, this.parity);

  /// The most payload bytes a sound twin carries with the default parity.
  static const int maxBytes = 167;

  /// The payload.
  final Uint8List payload;

  /// The sound, mono, from -1 to 1.
  final Float32List samples;

  /// Samples per second.
  final int sampleRate;

  /// Reed-Solomon bytes over the payload and its CRC.
  final int parity;

  /// How long the sound plays.
  Duration get duration =>
      Duration(microseconds: samples.length * 1000000 ~/ sampleRate);

  /// Payload bits per second of sound.
  double get bitsPerSecond => payload.length * 8 * sampleRate / samples.length;

  /// The sound as a mono 16-bit PCM WAV file.
  Uint8List wav() => soundWav(samples, sampleRate);
}
