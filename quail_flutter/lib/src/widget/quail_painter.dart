import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scene/quail_scene.dart';
import 'package:quail_flutter/src/widget/painter_parts.dart';
import 'package:quail_flutter/src/widget/qr_background.dart';
import 'package:quail_flutter/src/widget/quail_brushes.dart';

const Set<LayerRole> _underLogo = {
  LayerRole.decoration,
  LayerRole.data,
  LayerRole.timing,
};

/// Paints a [QuailScene]: background, data, logo, then patterns on top.
///
/// Paths and paints are built once per painter; a repaint only scales the
/// canvas and fills them.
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
  final QrBackground background;

  /// Decoded background image, if any.
  final ui.Image? backgroundImage;

  /// Decoded logo image, if any.
  final ui.Image? logoImage;

  /// Opacity of the contrast veil over the background image.
  final double veil;

  late final List<Paint> _paints = [
    for (final (role, _) in scene.layers)
      brushes.of(role).toPaint(scene.bounds),
  ];

  late final Paint _backgroundPaint = background.brush.toPaint(scene.bounds);

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = scene.bounds;
    final shape = RRect.fromRectAndRadius(
      bounds,
      Radius.circular(background.cornerRadius * 1024),
    );
    canvas
      ..save()
      ..scale(size.width / scene.width, size.height / scene.height)
      ..drawRRect(shape, _backgroundPaint);
    paintBackgroundImage(
      canvas,
      shape,
      scene,
      background,
      backgroundImage,
      veil,
    );
    _paintLayers(canvas, under: true);
    paintLogo(canvas, scene, logoImage);
    _paintLayers(canvas, under: false);
    canvas.restore();
  }

  void _paintLayers(Canvas canvas, {required bool under}) {
    for (var i = 0; i < scene.layers.length; i++) {
      final (role, path) = scene.layers[i];
      if (_underLogo.contains(role) == under) {
        canvas.drawPath(path, _paints[i]);
      }
    }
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
