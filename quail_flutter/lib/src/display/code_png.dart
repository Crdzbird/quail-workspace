import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/display/resolve_image.dart';
import 'package:quail_flutter/src/scene/artwork_cells.dart';
import 'package:quail_flutter/src/scene/scene_builder.dart';
import 'package:quail_flutter/src/widget/quail_code.dart';
import 'package:quail_flutter/src/widget/scene_painting.dart';

/// [code] drawn as a PNG [size] pixels wide, with its background, logo and
/// brushes, for a share sheet or a file (ADR 0035). Motion is left out.
Future<Uint8List> codePng(QuailCode code, {int size = 1024}) async {
  final logo = code.logo;
  final logoImage = await resolveImage(logo?.image);
  var spec = logo?.spec;
  if (logo != null && logoImage != null && logo.followArtwork) {
    spec = spec!.withArtwork(
      await artworkCells(logoImage, aspect: logoAspect(spec)),
    );
  }
  final scene = await buildSceneInBackground(
    data: code.data,
    encodeOptions: code.encodeOptions,
    style: code.style,
    logo: spec,
    autoRaiseEcc: logo?.autoRaiseEcc ?? true,
  );
  final canvasSize = Size(size.toDouble(), size * scene.height / scene.width);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final background = code.background;
  paintBackground(
    canvas,
    canvasSize,
    scene,
    background,
    background.brush.toPaint(scene.bounds),
    await resolveImage(background.image),
    0,
  );
  final tint = logo != null && logo.tint
      ? (code.brushes.fillOf(LayerRole.data).toPaint(scene.bounds)
          ..blendMode = BlendMode.srcIn)
      : null;
  paintCode(
    canvas,
    canvasSize,
    scene,
    layerPaints(scene, code.brushes),
    logoImage,
    tint: tint,
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(
    canvasSize.width.round(),
    canvasSize.height.round(),
  );
  picture.dispose();
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return png!.buffer.asUint8List();
}
