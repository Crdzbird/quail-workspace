import 'dart:math';

import 'package:quail/src/screen/screen_light.dart';

/// The dark module levels of a screen code over a [background] grey and
/// their swing in relative luminance (ADR 0086): the linear light of
/// [delta] levels above the background (below it near white) is added in
/// the first frame and taken away in the second, so the two average to
/// the background's light; near black and white the step shrinks to what
/// fits.
(int, int, double) screenStep(int background, int delta) {
  final light = linearOf(background);
  final step = background + delta <= 255
      ? linearOf(background + delta) - light
      : light - linearOf(background - delta);
  final fits = min(step, min(light, 1 - light));
  final first = levelOf(light + fits).round();
  final second = levelOf(light - fits).round();
  return (first, second, linearOf(first) - linearOf(second));
}
