import 'dart:math' as math;
import 'dart:ui';

import 'package:quail/quail.dart';
import 'package:quail_flutter/src/analysis/scene_contrast.dart';
import 'package:quail_flutter/src/scene/quail_scene.dart';
import 'package:quail_flutter/src/widget/quail_background.dart';
import 'package:quail_flutter/src/widget/quail_brushes.dart';

/// Device pixels per module when [scene] is drawn at [size] logical pixels
/// with [devicePixelRatio].
double sceneModulePixels(
  QuailScene scene,
  Size size,
  double devicePixelRatio,
) =>
    math.min(size.width / scene.width, size.height / scene.height) *
    1024 *
    devicePixelRatio;

/// Analyzes [scene] as `QuailCode` draws it with [brushes] on [background]
/// at [size] logical pixels (R6, ADR 0022). Contrast comes from the solid
/// and gradient colours; for an image background pass the ratio
/// `imageContrast` measured as [imageContrast], otherwise the background is
/// flagged as unmeasured.
QrScannabilityReport analyzeScene(
  QuailScene scene, {
  required Size size,
  double devicePixelRatio = 1,
  QuailBrushes brushes = const QuailBrushes(),
  QuailBackground background = const QuailBackground(),
  double? imageContrast,
}) {
  final c = sceneContrast(brushes, background);
  final image = background.image != null;
  return QrAnalyzer(style: scene.style).analyze(
    scene.code,
    hidden: scene.hidden,
    contrast: image ? imageContrast : c.ratio,
    modulePixels: sceneModulePixels(scene, size, devicePixelRatio),
    inverted: c.inverted,
    unmeasuredBrush: image ? imageContrast == null : c.unmeasured,
  );
}
