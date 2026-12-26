import 'dart:math';

/// The largest change in relative luminance allowed between the two
/// frames of a screen code (ADR 0086): WCAG 2.2 counts a pair of opposing
/// changes of 10% of the maximum relative luminance or more as a flash.
const double maxScreenSwing = 0.1;

/// The linear light, 0 to 1, of an sRGB grey [level], 0 to 255: its
/// relative luminance.
double linearOf(num level) {
  final v = level / 255;
  return v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4).toDouble();
}

/// The sRGB grey level, 0 to 255 and not rounded, of [linear] light,
/// clamped to 0 and 1.
double levelOf(double linear) {
  final l = linear.clamp(0.0, 1.0);
  final v = l <= 0.0031308 ? l * 12.92 : 1.055 * pow(l, 1 / 2.4) - 0.055;
  return v * 255;
}

/// [linearOf] of every 8-bit level, for speed.
final List<double> linearLevels = List.unmodifiable([
  for (var v = 0; v < 256; v++) linearOf(v),
]);
