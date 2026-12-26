import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:quail_flutter/src/scene/quail_scene.dart';
import 'package:quail_flutter/src/widget/quail_background.dart';
import 'package:quail_flutter/src/widget/scene_painting.dart';

/// Paints the background of a scene in its own layer, so it is kept while
/// the code animates (R9).
final class BackgroundPainter extends CustomPainter {
  /// Creates a painter.
  new({
    required this.scene,
    required this.background,
    this.image,
    this.veil = 0,
  });

  /// The scene whose bounds the background fills.
  final QuailScene scene;

  /// Background configuration.
  final QuailBackground background;

  /// Decoded background image, if any.
  final ui.Image? image;

  /// Opacity of the contrast veil over the image.
  final double veil;

  /// How many times this painter painted; tests use it.
  int paints = 0;

  late final Paint _fill = background.brush.toPaint(scene.bounds);

  @override
  void paint(Canvas canvas, Size size) {
    paints++;
    paintBackground(canvas, size, scene, background, _fill, image, veil);
  }

  @override
  bool shouldRepaint(BackgroundPainter oldDelegate) =>
      oldDelegate.scene.bounds != scene.bounds ||
      oldDelegate.background != background ||
      oldDelegate.image != image ||
      oldDelegate.veil != veil;
}
