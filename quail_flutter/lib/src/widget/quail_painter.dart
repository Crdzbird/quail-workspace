import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:quail_flutter/src/scene/quail_scene.dart';
import 'package:quail_flutter/src/widget/quail_background.dart';
import 'package:quail_flutter/src/widget/quail_brushes.dart';
import 'package:quail_flutter/src/widget/scene_painting.dart';

/// Paints a [QuailScene]: background, data, logo, then patterns on top.
///
/// Paths and paints are built once per painter; a repaint only scales the
/// canvas and fills them. `QuailCode` uses separate painters for the
/// background and the code so animations repaint only the code.
final class QuailPainter extends CustomPainter {
  /// Creates a painter.
  new({
    required this.scene,
    required this.brushes,
    required this.background,
    this.backgroundImage,
    this.logoImage,
    this.veil = 0,
  });

  /// The scene to paint.
  final QuailScene scene;

  /// Layer brushes.
  final QuailBrushes brushes;

  /// Background configuration.
  final QuailBackground background;

  /// Decoded background image, if any.
  final ui.Image? backgroundImage;

  /// Decoded logo image, if any.
  final ui.Image? logoImage;

  /// Opacity of the contrast veil over the background image.
  final double veil;

  late final List<LayerStrokes> _paints = layerPaints(scene, brushes);

  late final Paint _backgroundPaint = background.brush.toPaint(scene.bounds);

  @override
  void paint(Canvas canvas, Size size) {
    paintBackground(
      canvas,
      size,
      scene,
      background,
      _backgroundPaint,
      backgroundImage,
      veil,
    );
    paintCode(canvas, size, scene, _paints, logoImage);
  }

  @override
  bool shouldRepaint(QuailPainter oldDelegate) =>
      oldDelegate.scene != scene ||
      oldDelegate.brushes != brushes ||
      oldDelegate.background != background ||
      oldDelegate.backgroundImage != backgroundImage ||
      oldDelegate.logoImage != logoImage ||
      oldDelegate.veil != veil;
}
