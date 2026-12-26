import 'dart:math';
import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:quail/src/screen/qr_screen_frames.dart';
import 'package:quail/src/screen/screen_exposure.dart';
import 'package:quail/src/screen/screen_light.dart';

/// A simulated phone camera filming a screen code (ADR 0086): a rolling
/// shutter whose rows start [readout] seconds apart from top to bottom,
/// each exposed for [exposure] seconds, [framesPerSecond] captures a
/// second from [start], with Gaussian sensor noise of [noise] grey
/// levels. It sees the screen pixel for pixel.
@immutable
final class QrScreenCamera {
  /// Creates a camera.
  const factory({
    double framesPerSecond,
    double exposure,
    double readout,
    double start,
    double noise,
    int seed,
  }) = QrScreenCamera._;

  const new _({
    this.framesPerSecond = 30,
    this.exposure = 1 / 500,
    this.readout = 0.02,
    this.start = 0,
    this.noise = 2,
    this.seed = 1,
  });

  /// Captures per second.
  final double framesPerSecond;

  /// Seconds each row gathers light.
  final double exposure;

  /// Seconds from the first row's start to the last's.
  final double readout;

  /// When the first capture starts, in seconds after the screen's first
  /// refresh.
  final double start;

  /// Standard deviation of the sensor noise, in grey levels.
  final double noise;

  /// Seed of the noise.
  final int seed;

  /// Capture number [index] of [frames] alternating on a screen that
  /// refreshes [refreshRate] times a second: grey pixels, light gathered
  /// linearly and encoded as sRGB.
  Uint8List capture(QrScreenFrames frames, double refreshRate, int index) {
    final random = Random(seed * 7919 + index);
    final w = frames.width;
    final out = Uint8List(w * w);
    for (var y = 0; y < w; y++) {
      final t0 = start + index / framesPerSecond + readout * y / w;
      final a = exposureInFirst(t0, exposure, refreshRate, y / w);
      for (var x = 0; x < w; x++) {
        final i = y * w + x;
        final light =
            a * linearLevels[frames.first[i]] +
            (1 - a) * linearLevels[frames.second[i]];
        final g =
            sqrt(-2 * log(1 - random.nextDouble())) *
            cos(2 * pi * random.nextDouble());
        out[i] = (levelOf(light) + g * noise).round().clamp(0, 255);
      }
    }
    return out;
  }
}
