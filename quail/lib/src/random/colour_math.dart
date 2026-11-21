import 'package:quail/src/api/qr_color.dart';
import 'package:quail/src/random/srgb_linear.dart';

/// WCAG 2 relative luminance of [c] in millionths.
int luminance(QrColor c) =>
    (2126 * srgbLinear[c.r] + 7152 * srgbLinear[c.g] + 722 * srgbLinear[c.b]) ~/
    10000;

/// WCAG 2 contrast ratio between [a] and [b], 1 to 21.
double contrastOf(QrColor a, QrColor b) {
  final la = luminance(a) + 50000;
  final lb = luminance(b) + 50000;
  return la > lb ? la / lb : lb / la;
}

/// Whether [a] and [b] reach a contrast of [tenths] / 10, in integers.
bool reaches(QrColor a, QrColor b, int tenths) {
  final la = luminance(a) + 50000;
  final lb = luminance(b) + 50000;
  return la > lb ? la * 10 >= tenths * lb : lb * 10 >= tenths * la;
}

double _channel(double p, double q, double t) {
  final h = t < 0 ? t + 1 : (t > 1 ? t - 1 : t);
  if (h < 1 / 6) {
    return p + (q - p) * 6 * h;
  }
  if (h < 1 / 2) {
    return q;
  }
  return h < 2 / 3 ? p + (q - p) * (2 / 3 - h) * 6 : p;
}

/// An opaque colour from [hue] in degrees and [saturation] and
/// [lightness] from 0 to 1, with only exactly rounded arithmetic.
QrColor hsl(int hue, double saturation, double lightness) {
  final h = (hue % 360) / 360;
  final q = lightness < 0.5
      ? lightness * (1 + saturation)
      : lightness + saturation - lightness * saturation;
  final p = 2 * lightness - q;
  int byte(double v) => (v * 255).round().clamp(0, 255);
  final r = byte(_channel(p, q, h + 1 / 3));
  final g = byte(_channel(p, q, h));
  final b = byte(_channel(p, q, h - 1 / 3));
  return QrColor(0xFF000000 | r << 16 | g << 8 | b);
}
