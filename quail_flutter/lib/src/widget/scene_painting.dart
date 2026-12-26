import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/brush/palette_brush.dart';
import 'package:quail_flutter/src/scene/quail_scene.dart';
import 'package:quail_flutter/src/widget/draw_layer.dart';
import 'package:quail_flutter/src/widget/painter_parts.dart';
import 'package:quail_flutter/src/widget/quail_background.dart';
import 'package:quail_flutter/src/widget/quail_brushes.dart';

const Set<LayerRole> _underLogo = {
  LayerRole.decoration,
  LayerRole.decorationEdge,
  LayerRole.data,
  LayerRole.timing,
};

/// The paths of one layer and the paint of each.
typedef LayerStrokes = List<(Path, Paint)>;

LayerStrokes _strokes(QuailScene scene, QuailBrushes brushes, int i) {
  final (role, path) = scene.layers[i];
  final brush = brushes.fillOf(role);
  final slots = i < scene.slots.length ? scene.slots[i] : const <Path>[];
  if (brush is! PaletteBrush || slots.isEmpty) {
    return [(path, brush.toPaint(scene.bounds))];
  }
  return [for (final (s, p) in slots.indexed) (p, brush.slotPaint(s))];
}

/// The paths and paints of every layer of [scene], in layer order; a
/// [PaletteBrush] on a palette layer paints each slot in its colour.
List<LayerStrokes> layerPaints(QuailScene scene, QuailBrushes brushes) => [
  for (var i = 0; i < scene.layers.length; i++) _strokes(scene, brushes, i),
];

/// Paints the background fill, image and veil of [scene] into [size].
void paintBackground(
  Canvas canvas,
  Size size,
  QuailScene scene,
  QuailBackground background,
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
/// data and the patterns, in [tint] when given.
void paintCode(
  Canvas canvas,
  Size size,
  QuailScene scene,
  List<LayerStrokes> paints,
  ui.Image? logo, {
  Paint? tint,
}) {
  canvas
    ..save()
    ..scale(size.width / scene.width, size.height / scene.height);
  for (final under in [true, false]) {
    for (var i = 0; i < scene.layers.length; i++) {
      final (role, _) = scene.layers[i];
      if (_underLogo.contains(role) == under) {
        for (final (path, paint) in paints[i]) {
          drawLayer(canvas, role, path, paint, scene.outline);
        }
      }
    }
    if (under) {
      paintLogo(canvas, scene, logo, tint: tint);
    }
  }
  canvas.restore();
}
