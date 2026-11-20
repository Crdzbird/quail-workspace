import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scene/quail_scene.dart';
import 'package:quail_flutter/src/widget/draw_layer.dart';
import 'package:quail_flutter/src/widget/painter_parts.dart';
import 'package:quail_flutter/src/widget/qr_background.dart';
import 'package:quail_flutter/src/widget/quail_brushes.dart';

const Set<LayerRole> _underLogo = {
  LayerRole.decoration,
  LayerRole.decorationEdge,
  LayerRole.data,
  LayerRole.timing,
};

/// One paint per layer of [scene], in layer order.
List<Paint> layerPaints(QuailScene scene, QuailBrushes brushes) => [
  for (final (role, _) in scene.layers) brushes.of(role).toPaint(scene.bounds),
];

/// Paints the background fill, image and veil of [scene] into [size].
void paintBackground(
  Canvas canvas,
  Size size,
  QuailScene scene,
  QrBackground background,
  Paint fill,
  ui.Image? image,
  double veil,
) {
  final outline = scene.outline;
  final shape = outline != null && background.shape == QrBackgroundShape.outline
      ? outline
      : (Path()..addRRect(
          RRect.fromRectAndRadius(
            scene.bounds,
            Radius.circular(background.cornerRadius * 1024),
          ),
        ));
  canvas
    ..save()
    ..scale(size.width / scene.width, size.height / scene.height)
    ..drawPath(shape, fill);
  paintBackgroundImage(canvas, shape, scene, background, image, veil);
  canvas.restore();
}

/// Paints the layers of [scene] with [paints] and the [logo] between the
/// data and the patterns.
void paintCode(
  Canvas canvas,
  Size size,
  QuailScene scene,
  List<Paint> paints,
  ui.Image? logo,
) {
  canvas
    ..save()
    ..scale(size.width / scene.width, size.height / scene.height);
  for (final under in [true, false]) {
    for (var i = 0; i < scene.layers.length; i++) {
      final (role, path) = scene.layers[i];
      if (_underLogo.contains(role) == under) {
        drawLayer(canvas, role, path, paints[i], scene.outline);
      }
    }
    if (under) {
      paintLogo(canvas, scene, logo);
    }
  }
  canvas.restore();
}
