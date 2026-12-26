import 'dart:typed_data';

import 'package:quail/src/simulate/blur.dart';

/// [change], how far each of [width] by [height] pixels moved, as a
/// grey picture of the code (ADR 0086): pixels that moved most are dark,
/// still ones light, scaled so the 98th percentile is black, then
/// smoothed by a box blur of [radius] pixels. Null when nothing moved.
Uint8List? changeImage(
  List<int> change,
  int width,
  int height, {
  int radius = 1,
}) {
  final sorted = [...change]..sort();
  final top = sorted[(sorted.length * 0.98).floor()];
  if (top <= 0) {
    return null;
  }
  final px = Uint8List.fromList([
    for (final c in change) 255 - (255 * c ~/ top).clamp(0, 255),
  ]);
  return blur((px: px, w: width, h: height), radius).px;
}
