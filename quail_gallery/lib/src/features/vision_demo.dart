import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/showcase/labelled_code.dart';

const _red = Color(0xFFD32F2F);
const _night = Color(0xFF101010);

Widget _seen(QrColorVision vision, double ratio) {
  final fg = simulateColorVision(_red, vision);
  final bg = simulateColorVision(_night, vision);
  return labelledCode(
    '${vision.name}: ${ratio.toStringAsFixed(2)}',
    QuailCode(
      data: 'https://example.com/vision',
      brushes: QuailBrushes(foreground: SolidBrush(fg)),
      background: QuailBackground(brush: SolidBrush(bg)),
    ),
  );
}

/// One red-on-dark code as each kind of colour vision sees it, with its
/// worst contrast ratio.
Widget visionDemo() {
  final worst = colorVisionContrast(
    const SolidBrush(_red),
    const SolidBrush(_night),
  )!;
  return Wrap(
    spacing: 16,
    runSpacing: 16,
    children: [
      for (final MapEntry(:key, :value) in worst.entries) _seen(key, value),
    ],
  );
}
