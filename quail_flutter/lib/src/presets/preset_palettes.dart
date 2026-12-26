import 'package:flutter/painting.dart';
import 'package:quail_flutter/src/brush/linear_gradient_brush.dart';
import 'package:quail_flutter/src/brush/qr_brush.dart';
import 'package:quail_flutter/src/brush/solid_brush.dart';

/// The colours of the presets, by name: a module brush and a ground, every
/// pair at least 4.5:1.
const Map<String, (QrBrush, Color)> presetPalettes = {
  'ink': (SolidBrush(Color(0xFF1B1F24)), Color(0xFFFFFFFF)),
  'midnight': (
    LinearGradientBrush(colors: [Color(0xFF0B1F3A), Color(0xFF1E4E8C)]),
    Color(0xFFF4F7FB),
  ),
  'forest': (
    LinearGradientBrush(colors: [Color(0xFF0E3B2E), Color(0xFF2E6B33)]),
    Color(0xFFF3F8F2),
  ),
  'sunset': (
    LinearGradientBrush(colors: [Color(0xFF7A1F3D), Color(0xFFA63A0A)]),
    Color(0xFFFFF7F0),
  ),
  'plum': (
    LinearGradientBrush(colors: [Color(0xFF3B0D4C), Color(0xFF7B1F99)]),
    Color(0xFFFBF5FC),
  ),
};
