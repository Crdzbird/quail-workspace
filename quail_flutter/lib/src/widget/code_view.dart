import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:quail_flutter/src/motion/motion_driver.dart';
import 'package:quail_flutter/src/scene/quail_scene.dart';
import 'package:quail_flutter/src/widget/background_painter.dart';
import 'package:quail_flutter/src/widget/code_painter.dart';
import 'package:quail_flutter/src/widget/quail_code.dart';

/// The widget tree of a [QuailCode]: semantics, aspect ratio, and the
/// background and code painters, each behind its own repaint boundary so
/// the background is kept while the code animates (R9).
Widget codeView({
  required QuailCode widget,
  required QuailScene scene,
  required MotionDriver motion,
  ui.Image? background,
  ui.Image? logo,
  double veil = 0,
}) {
  Widget painted = Builder(
    builder: (context) => Stack(
      alignment: Alignment.topLeft,
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: CustomPaint(
            isComplex: true,
            painter: BackgroundPainter(
              scene: scene,
              background: widget.background,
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
              brushes: widget.brushes,
              motion: motion,
              logo: logo,
              tintLogo: widget.logo?.tint ?? false,
              devicePixelRatio:
                  MediaQuery.maybeDevicePixelRatioOf(context) ?? 1,
            ),
          ),
        ),
      ],
    ),
  );
  if (widget.motion?.pauseOnTouch ?? false) {
    painted = Listener(
      onPointerDown: (_) => motion.clock.touch(down: true),
      onPointerUp: (_) => motion.clock.touch(down: false),
      onPointerCancel: (_) => motion.clock.touch(down: false),
      child: painted,
    );
  }
  return Builder(
    builder: (context) => Semantics(
      label: widget.label,
      textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
      image: true,
      container: true,
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: scene.width / scene.height,
        child: painted,
      ),
    ),
  );
}

/// What a [QuailCode] shows without a scene: its error builder's widget
/// for [error], or nothing.
Widget emptyView(BuildContext context, QuailCode widget, Object? error) =>
    (error == null ? null : widget.errorBuilder?.call(context, error)) ??
    const SizedBox.shrink();
