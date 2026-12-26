import 'package:quail/src/screen/screen_light.dart';
import 'package:quail/src/screen/screen_step.dart';

/// The levels a dark module shows in the first and the second frame of a
/// screen code over a [background] grey (ADR 0086): the linear light of
/// [delta] levels above the background (below it near white) is added in
/// the first frame and taken away in the second, so the two average to
/// the background's light; near black and white the step shrinks to what
/// fits. Throws an [ArgumentError] when the frames would differ in
/// relative luminance by `maxScreenSwing` or more.
(int, int) screenLevels(int background, int delta) {
  final (first, second, swing) = screenStep(background, delta);
  if (swing >= maxScreenSwing) {
    throw ArgumentError.value(delta, 'delta', 'swings $swing in luminance');
  }
  return (first, second);
}
