import 'dart:math' as math;
import 'dart:ui';

import 'package:quail_flutter/src/contrast/qr_color_vision.dart';

const Map<QrColorVision, List<double>> _machado = {
  QrColorVision.protanopia: [
    0.152286,
    1.052583,
    -0.204868,
    0.114503,
    0.786281,
    0.099216,
    -0.003882,
    -0.048116,
    1.051998,
  ],
  QrColorVision.deuteranopia: [
    0.367322,
    0.860646,
    -0.227968,
    0.280085,
    0.672501,
    0.047413,
    -0.011820,
    0.042940,
    0.968881,
  ],
  QrColorVision.tritanopia: [
    1.255528,
    -0.076749,
    -0.178779,
    -0.078411,
    0.930809,
    0.147602,
    0.004733,
    0.691367,
    0.303900,
  ],
};

double _linear(double c) =>
    c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

double _gamma(double c) => c <= 0.0031308
    ? c * 12.92
    : 1.055 * math.pow(c, 1 / 2.4).toDouble() - 0.055;

/// How [color] looks with [vision], from the matrices of Machado, Oliveira
/// and Fernandes (2009) at full severity, applied in linear sRGB.
Color simulateColorVision(Color color, QrColorVision vision) {
  final m = _machado[vision];
  if (m == null) {
    return color;
  }
  final rgb = [_linear(color.r), _linear(color.g), _linear(color.b)];
  double row(int i) =>
      (m[3 * i] * rgb[0] + m[3 * i + 1] * rgb[1] + m[3 * i + 2] * rgb[2]).clamp(
        0,
        1,
      );
  return Color.from(
    alpha: color.a,
    red: _gamma(row(0)),
    green: _gamma(row(1)),
    blue: _gamma(row(2)),
  );
}
