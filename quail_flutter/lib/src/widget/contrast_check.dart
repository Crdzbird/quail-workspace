import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:quail_flutter/src/contrast/contrast_guard.dart';
import 'package:quail_flutter/src/contrast/contrast_report.dart';
import 'package:quail_flutter/src/contrast/image_contrast.dart';
import 'package:quail_flutter/src/scene/quail_scene.dart';
import 'package:quail_flutter/src/widget/quail_code.dart';

void _warn(QrContrastReport report) {
  if (kDebugMode && !report.ok) {
    debugPrint(
      'quail: contrast ratio ${report.ratio.toStringAsFixed(2)} is below '
      '${report.threshold}; scanners may fail to read this code.',
    );
  }
}

/// Reports the brush contrast of [widget] after the current frame. With an
/// image background the image measurement reports instead.
void reportBrushContrast(QuailCode widget) {
  if (widget.background.image != null) {
    return;
  }
  final report = brushContrast(
    widget.brushes.foreground,
    widget.background.brush,
    threshold: widget.contrast.threshold,
  );
  if (report == null) {
    return;
  }
  _warn(report);
  final callback = widget.contrast.onReport;
  if (callback != null) {
    WidgetsBinding.instance.addPostFrameCallback((_) => callback(report));
  }
}

/// Measures an image background of [widget] under the light modules.
Future<QrContrastReport?> measureImageContrast(
  ui.Image image,
  QuailScene scene,
  QuailCode widget,
) async {
  final data = await image.toByteData();
  final colors = widget.brushes.foreground.colors;
  if (data == null || colors.isEmpty) {
    return null;
  }
  final report = imageContrast(
    rgba: data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    width: image.width,
    height: image.height,
    scene: scene,
    foreground: colors.reduce(
      (a, b) => a.computeLuminance() >= b.computeLuminance() ? a : b,
    ),
    threshold: widget.contrast.threshold,
    adjust: widget.contrast.adjust,
  );
  _warn(report);
  return report;
}

/// Measures [image] under [scene] for [widget] and, while [isMounted],
/// applies the veil through [setVeil] and reports.
Future<void> applyImageContrast(
  ui.Image image,
  QuailScene? scene,
  QuailCode widget, {
  required bool Function() isMounted,
  required void Function(double veil) setVeil,
}) async {
  final report = scene == null
      ? null
      : await measureImageContrast(image, scene, widget);
  if (!isMounted() || report == null) {
    return;
  }
  setVeil(widget.contrast.adjust ? report.veil : 0);
  widget.contrast.onReport?.call(report);
}
