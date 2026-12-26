import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/motion/module_shaders.dart';
import 'package:quail_flutter/src/motion/motion_driver.dart';
import 'package:quail_flutter/src/motion/transition_painting.dart';
import 'package:quail_flutter/src/scene/quail_scene.dart';
import 'package:quail_flutter/src/widget/quail_brushes.dart';
import 'package:quail_flutter/src/widget/scene_painting.dart';

/// Paints the code's layers and logo. It repaints on each tick of the
/// [motion] clock without rebuilding widgets, and draws the static scene
/// when the motion is settled (R8, R9).
final class CodePainter extends CustomPainter {
  /// Creates a painter.
  new({
    required this.scene,
    required this.brushes,
    required this.motion,
    this.logo,
    this.tintLogo = false,
    this.devicePixelRatio = 1,
  }) : super(repaint: motion.clock);

  /// The scene shown when settled.
  final QuailScene scene;

  /// Layer brushes.
  final QuailBrushes brushes;

  /// The motion driver.
  final MotionDriver motion;

  /// Decoded logo image, if any.
  final ui.Image? logo;

  /// Whether the logo is painted in the data brush.
  final bool tintLogo;

  /// Device pixels per logical pixel, for anti-aliasing in animations.
  final double devicePixelRatio;

  late final List<LayerStrokes> _paints = layerPaints(scene, brushes);
  late final Paint? _tint = tintLogo
      ? (brushes.fillOf(LayerRole.data).toPaint(scene.bounds)
          ..blendMode = BlendMode.srcIn)
      : null;

  /// How many times this painter painted; tests use it.
  int paints = 0;

  @override
  void paint(Canvas canvas, Size size) {
    paints++;
    final transition = motion.transition;
    final t = motion.progress;
    if (transition == null || t >= 1) {
      paintCode(canvas, size, scene, _paints, logo, tint: _tint);
      return;
    }
    transition.prepare(moduleProgram);
    paintTransition(
      canvas,
      size,
      transition,
      t,
      devicePixelRatio,
      logo,
      tint: _tint,
    );
  }

  @override
  bool shouldRepaint(CodePainter oldDelegate) =>
      oldDelegate.scene != scene ||
      oldDelegate.brushes != brushes ||
      oldDelegate.motion != motion ||
      oldDelegate.logo != logo ||
      oldDelegate.tintLogo != tintLogo ||
      oldDelegate.devicePixelRatio != devicePixelRatio;
}
