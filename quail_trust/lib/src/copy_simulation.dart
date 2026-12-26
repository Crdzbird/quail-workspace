import 'dart:math';
import 'dart:typed_data';

import 'package:quail/internal.dart';

Gray _threshold(Gray g) {
  final px = Uint8List(g.px.length);
  for (var i = 0; i < px.length; i++) {
    px[i] = g.px[i] < 128 ? 0 : 255;
  }
  return (px: px, w: g.w, h: g.h);
}

/// A model of printing digital [g], one pixel a printer dot (ADR 0079):
/// ink spreads by [spread] dots, paper and ink vary by [jitter] gray
/// levels, and ink lands where the result is darker than half. Used by the
/// copy detection tests and study; tuned on nothing real.
Gray simulatePrint(
  Gray g,
  Random random, {
  int spread = 1,
  double jitter = 40,
}) => _threshold(dim(blur(g, spread), 1, random, noise: jitter));

/// A model of a camera photographing print [g]: lens blur of [blurDots]
/// printer dots, [scale] camera pixels per printer dot, and sensor noise of
/// [noise] gray levels (ADR 0079).
Gray simulateCamera(
  Gray g,
  Random random, {
  required double scale,
  int blurDots = 1,
  double noise = 4,
}) => dim(shrink(blur(g, blurDots), scale), 1, random, noise: noise);

/// A model of photocopying print [g] (ADR 0079): scanned with a blur of
/// [scanBlur] dots (0 for a sharp scanner) and noise of [scanNoise]
/// levels, thresholded, and printed again by [simulatePrint].
Gray simulateCopy(
  Gray g,
  Random random, {
  int scanBlur = 1,
  double scanNoise = 8,
}) => simulatePrint(
  _threshold(dim(blur(g, scanBlur), 1, random, noise: scanNoise)),
  random,
);
