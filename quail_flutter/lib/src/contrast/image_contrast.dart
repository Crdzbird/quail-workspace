import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:quail_flutter/src/contrast/contrast_guard.dart';
import 'package:quail_flutter/src/contrast/contrast_report.dart';
import 'package:quail_flutter/src/scene/quail_scene.dart';

Color _veiled(Color c, double veil) => Color.from(
  alpha: 1,
  red: c.r + (1 - c.r) * veil,
  green: c.g + (1 - c.g) * veil,
  blue: c.b + (1 - c.b) * veil,
);

/// Measures an image background (RGBA bytes, drawn to cover the code)
/// under every light module against [foreground]. Uses the 5th percentile
/// of the light samples, and when [adjust] finds the lightest white veil
/// (in steps of 0.05) that reaches [threshold].
QrContrastReport imageContrast({
  required Uint8List rgba,
  required int width,
  required int height,
  required QuailScene scene,
  required Color foreground,
  double threshold = 3,
  bool adjust = true,
}) {
  final code = scene.code;
  const unit = 1024.0;
  final origin = (scene.width / unit - code.size) / 2;
  final scale = math.max(scene.width / width, scene.height / height);
  final dx = (scene.width - width * scale) / 2;
  final dy = (scene.height - height * scale) / 2;
  final samples = <Color>[];
  for (var y = 0; y < code.size; y++) {
    for (var x = 0; x < code.size; x++) {
      if (code.isDark(x, y)) {
        continue;
      }
      final ix = (((origin + x + 0.5) * unit - dx) / scale).floor();
      final iy = (((origin + y + 0.5) * unit - dy) / scale).floor();
      final i = 4 * (iy.clamp(0, height - 1) * width + ix.clamp(0, width - 1));
      samples.add(Color.fromARGB(255, rgba[i], rgba[i + 1], rgba[i + 2]));
    }
  }
  double percentile(double veil) {
    final ratios = [
      for (final s in samples) contrastRatio(foreground, _veiled(s, veil)),
    ]..sort();
    return ratios[(ratios.length - 1) * 5 ~/ 100];
  }

  var veil = 0.0;
  var ratio = percentile(0);
  for (var step = 1; adjust && ratio < threshold && step <= 20; step++) {
    veil = step / 20;
    ratio = percentile(veil);
  }
  return QrContrastReport(ratio: ratio, threshold: threshold, veil: veil);
}
