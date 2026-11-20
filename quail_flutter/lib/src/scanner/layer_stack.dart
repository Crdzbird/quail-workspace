import 'package:flutter/widgets.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scanner/gesture_layer.dart';
import 'package:quail_flutter/src/scanner/layer_frame.dart';
import 'package:quail_flutter/src/scanner/overlay/overlay_painter.dart';
import 'package:quail_flutter/src/scanner/preview_geometry.dart';
import 'package:quail_flutter/src/scanner/preview_source.dart';
import 'package:quail_flutter/src/scanner/scan_placement.dart';
import 'package:quail_flutter/src/scanner/scanner_controls.dart';
import 'package:quail_flutter/src/scanner/scanner_layers.dart';
import 'package:quail_flutter/src/scanner/view_codes.dart';
import 'package:quail_flutter/src/scanner/window_crop.dart';
import 'package:quail_flutter/src/scanner/window_shape.dart';

const Map<QrFit, BoxFit> _fits = {
  QrFit.cover: BoxFit.cover,
  QrFit.contain: BoxFit.contain,
  QrFit.fill: BoxFit.fill,
};

/// The stack of [layers] over [source] with geometry [g] in [size].
Widget layerStack(
  BuildContext context,
  ScannerLayers layers,
  PreviewSource source,
  PreviewGeometry g,
  Size size,
) {
  final scanner = layers.scanner;
  final c = scanner.controller;
  final view = g.viewport(size, fit: scanner.fit);
  final w = scanner.window;
  final follow = w.placement == ScanPlacement.followCode;
  final rect = layers.moved ?? w.boundsIn(size);
  final path = w.shape.build(rect);
  c.setWindow(
    follow ? null : windowCrop(rect.inflate(w.margin), view),
    keep: follow || identical(w.shape, WindowShape.rect)
        ? null
        : (r) => path.contains(viewCenter(view, r)),
  );
  return Stack(
    fit: StackFit.expand,
    children: [
      ClipRect(
        child: FittedBox(
          fit: _fits[scanner.fit]!,
          child: SizedBox.fromSize(
            size: g.upright,
            child: source.buildPreview(context),
          ),
        ),
      ),
      GestureLayer(
        controller: c,
        geometry: g,
        fit: scanner.fit,
        movable: w.placement == ScanPlacement.draggable ? rect : null,
        onMoved: layers.onMoved,
      ),
      IgnorePointer(
        child: CustomPaint(
          size: size,
          painter: OverlayPainter(
            scanner.overlays,
            (s) => layerFrame(layers, view, s, rect, follow: follow),
            repaint: Listenable.merge([layers.phase, layers.success, c.frame]),
          ),
        ),
      ),
      Positioned.fill(
        child: Semantics(
          liveRegion: true,
          label: layers.announced,
          child: const SizedBox.expand(),
        ),
      ),
      Positioned(
        left: 0,
        right: 0,
        bottom: 24,
        child:
            scanner.controlsBuilder?.call(context) ??
            ScannerControls(c, onPickImage: scanner.onPickImage),
      ),
    ],
  );
}
