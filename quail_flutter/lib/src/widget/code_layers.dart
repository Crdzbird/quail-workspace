import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:quail_flutter/src/motion/motion_driver.dart';
import 'package:quail_flutter/src/scene/quail_scene.dart';
import 'package:quail_flutter/src/theme/quail_theme.dart';
import 'package:quail_flutter/src/widget/background_painter.dart';
import 'package:quail_flutter/src/widget/code_painter.dart';
import 'package:quail_flutter/src/widget/quail_background.dart';
import 'package:quail_flutter/src/widget/quail_brushes.dart';
import 'package:quail_flutter/src/widget/quail_code.dart';

/// The background and code painters of [widget], each behind its own
/// repaint boundary, in the colours of the nearest `QuailTheme` when the
/// code sets none (ADR 0040).
Widget codeLayers({
  required QuailCode widget,
  required QuailScene scene,
  required MotionDriver motion,
  ui.Image? background,
  ui.Image? logo,
  double veil = 0,
}) => Builder(
  builder: (context) {
    final theme = QuailTheme.maybeOf(context);
    final plain = widget.background == const QuailBackground();
    final brushes = widget.brushes == const QuailBrushes()
        ? theme?.brushes ?? widget.brushes
        : widget.brushes;
    return Stack(
      alignment: Alignment.topLeft,
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: CustomPaint(
            isComplex: true,
            painter: BackgroundPainter(
              scene: scene,
              background: plain
                  ? theme?.background ?? widget.background
                  : widget.background,
              image: background,
              veil: veil,
            ),
          ),
        ),
        RepaintBoundary(
          child: CustomPaint(
            willChange: motion.transition != null,
            painter: CodePainter(
              scene: scene,
              brushes: brushes,
              motion: motion,
              logo: logo,
              tintLogo: widget.logo?.tint ?? false,
              devicePixelRatio:
                  MediaQuery.maybeDevicePixelRatioOf(context) ?? 1,
            ),
          ),
        ),
      ],
    );
  },
);
