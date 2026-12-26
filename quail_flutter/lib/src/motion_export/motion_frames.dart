import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/display/resolve_image.dart';
import 'package:quail_flutter/src/export/export_plan.dart';
import 'package:quail_flutter/src/motion/module_shaders.dart';
import 'package:quail_flutter/src/motion/quail_motion.dart';
import 'package:quail_flutter/src/motion/transition_builder.dart';
import 'package:quail_flutter/src/motion/transition_painting.dart';
import 'package:quail_flutter/src/widget/quail_code.dart';
import 'package:quail_flutter/src/widget/scene_painting.dart';

/// RGBA frames, [size] pixels square, of [code] revealing, or morphing
/// from [from] when given, as `QuailCode` animates with its motion (or a
/// default one) (ADR 0059).
Future<List<Uint8List>> motionFrames(
  QuailCode code, {
  QuailCode? from,
  int frames = 24,
  int size = 256,
}) async {
  final motion = code.motion ?? const QuailMotion();
  final to = await planExport(code);
  final start = from == null ? null : await planExport(from);
  final tr = buildTransition(
    from: start?.scene,
    to: to.scene,
    fromBrushes: from?.brushes ?? code.brushes,
    toBrushes: code.brushes,
    effect: motion.effect,
  )..prepare(await loadModuleProgram());
  final background = await resolveImage(code.background.image);
  final box = Size(size.toDouble(), size.toDouble());
  final tint = code.logo?.tint ?? false
      ? (code.brushes.fillOf(LayerRole.data).toPaint(to.scene.bounds)
          ..blendMode = BlendMode.srcIn)
      : null;
  final out = <Uint8List>[];
  for (var i = 0; i < frames; i++) {
    final t = motion.curve.transform(i / (frames - 1));
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final bg = code.background;
    paintBackground(
      canvas,
      box,
      to.scene,
      bg,
      bg.brush.toPaint(to.scene.bounds),
      background,
      0,
    );
    if (t >= 1) {
      paintCode(
        canvas,
        box,
        to.scene,
        layerPaints(to.scene, code.brushes),
        to.logo,
        tint: tint,
      );
    }
    if (t < 1) {
      paintTransition(canvas, box, tr, t, 1, to.logo, tint: tint);
    }
    final image = await recorder.endRecording().toImage(size, size);
    final data = await image.toByteData();
    out.add(data!.buffer.asUint8List());
    image.dispose();
  }
  return out;
}
