import 'package:flutter/widgets.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// Shows a code with round modules, squircle eyes and a gradient.
void main() => runApp(
  const ColoredBox(
    color: Color(0xFFFFFFFF),
    child: Center(
      child: SizedBox(
        width: 280,
        height: 280,
        child: QuailCode(
          data: 'https://pub.dev/packages/quail_flutter',
          style: QrStyle(
            data: ModuleStyle(shape: ModuleShape.circle, scale: 0.9),
            finderFrame: EyeStyle(shape: EyeShape.squircle),
            finderBall: EyeStyle(shape: EyeShape.squircle),
          ),
          brushes: QuailBrushes(
            foreground: LinearGradientBrush(
              colors: [Color(0xFF22303C), Color(0xFFC4572A)],
            ),
          ),
        ),
      ),
    ),
  ),
);
