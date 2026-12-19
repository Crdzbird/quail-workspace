import 'dart:convert';
import 'dart:io';

import 'package:quail/quail.dart';

/// Draws the code inside the quail of the README banner, with quail, and
/// reads it back. Arguments: a JSON list of x, y outline points, the text
/// and the SVG to write. Prints where the code sits.
void main(List<String> args) {
  final [outline, text, out] = args;
  final points = (jsonDecode(File(outline).readAsStringSync()) as List)
      .cast<List<dynamic>>()
      .map((p) => ((p[0] as num).toDouble(), (p[1] as num).toDouble()))
      .toList();
  final code = const QrEncoder().encode(text);
  final geometry = QrRenderer(
    style: QrStyle(
      data: const ModuleStyle(
        shape: ModuleShape.rounded,
        scale: 0.9,
        radius: 0.3,
      ),
      finderFrame: const EyeStyle(shape: EyeShape.squircle),
      finderBall: const EyeStyle(shape: EyeShape.squircle),
      alignmentFrame: const EyeStyle(shape: EyeShape.squircle),
      alignmentBall: const EyeStyle(shape: EyeShape.squircle),
      silhouette: QrSilhouette.custom(points, fit: true),
      silhouetteFit: SilhouetteFit.seamless,
      decorationSeed: 5,
    ),
  ).geometry(code);
  final raster = geometry.rasterize(8);
  final read = decodeFrame(
    FrameView(pixels: raster.gray, width: raster.width, height: raster.height),
  );
  if (!read.results.any((r) => r.text == text)) {
    stderr.writeln('the bird does not read back');
    exitCode = 1;
    return;
  }
  const ink = QrColor(0xFF22303C);
  File(out).writeAsStringSync(
    geometry.toSvg(
      const QrExportOptions(foreground: ink, background: QrColor.transparent),
    ),
  );
  final origin = geometry.symbolOrigin(code.size);
  stdout.writeln(
    jsonEncode({
      'width': geometry.widthModules,
      'height': geometry.heightModules,
      'size': code.size,
      'x': origin.x,
      'y': origin.y,
    }),
  );
}
