import 'dart:ui' as ui;

import 'package:quail/quail.dart';
import 'package:quail_flutter/src/display/resolve_image.dart';
import 'package:quail_flutter/src/scene/artwork_cells.dart';
import 'package:quail_flutter/src/scene/quail_scene.dart';
import 'package:quail_flutter/src/scene/run_off.dart';
import 'package:quail_flutter/src/scene/scene_builder.dart';
import 'package:quail_flutter/src/scene/scene_plan.dart';
import 'package:quail_flutter/src/widget/quail_code.dart';

/// What the exporters need from a code (ADR 0051): the geometry, the
/// scene with its logo placement, and the resolved logo image.
typedef ExportPlan = ({QrGeometry geometry, QuailScene scene, ui.Image? logo});

/// Plans [code] the way `QuailCode` draws it, logo artwork included.
Future<ExportPlan> planExport(QuailCode code) async {
  final logo = code.logo;
  final logoImage = await resolveImage(logo?.image);
  var spec = logo?.spec;
  if (logo != null && logoImage != null && logo.followArtwork) {
    spec = spec!.withArtwork(
      await artworkCells(logoImage, aspect: logoAspect(spec)),
    );
  }
  final plan = await runOff(
    () => planScene(
      data: code.data,
      encodeOptions: code.encodeOptions,
      style: code.style,
      logo: spec,
      autoRaiseEcc: logo?.autoRaiseEcc ?? true,
    ),
  );
  return (
    geometry: plan.geometry,
    scene: sceneFromPlan(plan, code.style),
    logo: logoImage,
  );
}

/// [rect] shrunk to the aspect of a [width] by [height] image, centred, as
/// `BoxFit.contain` places the logo.
ui.Rect containRect(ui.Rect rect, int width, int height) {
  final scale = (rect.width / width) < (rect.height / height)
      ? rect.width / width
      : rect.height / height;
  return ui.Rect.fromCenter(
    center: rect.center,
    width: width * scale,
    height: height * scale,
  );
}
