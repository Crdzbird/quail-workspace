import 'dart:io';

import 'package:quail/quail.dart';

/// Draws a styled code, checks that it scans, reads it back and writes it
/// to `code.svg`.
void main() {
  const link = 'https://pub.dev/packages/quail';
  const style = QrStyle(
    data: ModuleStyle(shape: ModuleShape.circle, scale: 0.9),
    finderFrame: EyeStyle(shape: EyeShape.squircle),
    finderBall: EyeStyle(shape: EyeShape.squircle),
  );
  final code = const QrEncoder().encode(link);
  final geometry = const QrRenderer(style: style).geometry(code);

  final report = const QrAnalyzer().analyze(code, geometry: geometry);
  stdout.writeln('Scannability: ${report.verdict.name}');

  final pixels = geometry.rasterize(8);
  final scan = decodeFrame(
    FrameView(
      pixels: pixels.gray,
      width: pixels.width,
      height: pixels.height,
    ),
  );
  stdout.writeln('Read back: ${scan.results.first.text}');

  final svg = geometry.toSvg(
    const QrExportOptions(foreground: QrColor(0xFF22303C), widthPx: 512),
  );
  File('code.svg').writeAsStringSync(svg);
}
