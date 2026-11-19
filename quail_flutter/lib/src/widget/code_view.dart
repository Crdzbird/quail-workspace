import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:quail_flutter/src/scene/quail_scene.dart';
import 'package:quail_flutter/src/widget/quail_code.dart';
import 'package:quail_flutter/src/widget/quail_painter.dart';

/// The widget tree of a [QuailCode]: semantics, aspect ratio, repaint
/// boundary and the custom painter.
Widget codeView({
  required QuailCode widget,
  required QuailScene scene,
  ui.Image? background,
  ui.Image? logo,
  double veil = 0,
}) {
  return Semantics(
    label: widget.label,
    image: true,
    container: true,
    excludeSemantics: true,
    child: AspectRatio(
      aspectRatio: scene.width / scene.height,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: QuailPainter(
            scene: scene,
            brushes: widget.brushes,
            background: widget.background,
            backgroundImage: background,
            logoImage: logo,
            veil: veil,
          ),
        ),
      ),
    ),
  );
}
