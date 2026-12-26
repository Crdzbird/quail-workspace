import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// A risky look for the Fix tab: its name, style and foreground colour.
typedef FixSample = ({String name, QrStyle style, Color color});

/// Looks past the safe envelope, one or more bounds each.
const List<FixSample> fixSamples = [
  (
    name: 'Thin dots',
    style: QrStyle(data: ModuleStyle(shape: ModuleShape.circle, scale: 0.45)),
    color: Color(0xFF22303C),
  ),
  (
    name: 'Flower eyes, no quiet zone',
    style: QrStyle(
      quietZone: 0,
      finderFrame: EyeStyle(shape: EyeShape.dotted),
      finderBall: EyeStyle(shape: EyeShape.flower),
    ),
    color: Color(0xFF5B2A86),
  ),
  (
    name: 'Faint spiral',
    style: QrStyle(
      pattern: QrPattern(style: QrPatternStyle.spiral, light: 0.4, dark: 0.7),
    ),
    color: Color(0xFF1B5E20),
  ),
  (
    name: 'Pale yellow bars',
    style: QrStyle(
      data: ModuleStyle(
        shape: ModuleShape.barsHorizontal,
        scale: 0.3,
        radius: 0.15,
      ),
    ),
    color: Color(0xFFFFD54F),
  ),
];
