import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:quail_flutter/src/scene/quail_scene.dart';
import 'package:quail_flutter/src/widget/qr_background.dart';

/// Paints the background [image] inside [shape], then the contrast [veil].
void paintBackgroundImage(
  Canvas canvas,
  RRect shape,
  QuailScene scene,
  QrBackground background,
  ui.Image? image,
  double veil,
) {
  if (image == null) {
    return;
  }
  canvas
    ..save()
    ..clipRRect(shape);
  paintImage(
    canvas: canvas,
    rect: scene.bounds,
    image: image,
    fit: background.fit,
    opacity: background.opacity,
    blendMode: background.blendMode,
  );
  if (veil > 0) {
    canvas.drawRRect(
      shape,
      Paint()..color = Color.fromRGBO(255, 255, 255, veil),
    );
  }
  canvas.restore();
}

/// Paints the logo [image] clipped to the scene's logo outline.
void paintLogo(
  Canvas canvas,
  QuailScene scene,
  ui.Image? image, {
  double opacity = 1,
}) {
  final rect = scene.logoRect;
  final clip = scene.logoClip;
  if (image == null || rect == null || clip == null) {
    return;
  }
  canvas
    ..save()
    ..clipPath(clip);
  paintImage(
    canvas: canvas,
    rect: rect,
    image: image,
    fit: BoxFit.contain,
    opacity: opacity,
  );
  canvas.restore();
}
