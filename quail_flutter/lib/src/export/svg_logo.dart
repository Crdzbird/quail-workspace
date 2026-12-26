import 'dart:ui' as ui;

import 'package:quail/quail.dart';
import 'package:quail_flutter/src/export/export_plan.dart';
import 'package:quail_flutter/src/export/logo_mask.dart';
import 'package:quail_flutter/src/export/png_data_uri.dart';

/// The SVG of the logo of [plan] drawn per [spec], clipped to its shape
/// minus the alignment patterns it overlaps, and, when [tintFill] is set,
/// painted with those fill attributes through the image's alpha. Returns
/// the definitions and the drawing.
Future<(String, String)> svgLogo(
  ExportPlan plan,
  QrLogo spec, {
  String? tintFill,
}) async {
  final image = plan.logo;
  final rect = plan.scene.logoRect;
  if (image == null || rect == null) {
    return ('', '');
  }
  final at = containRect(rect, image.width, image.height);
  final origin = plan.geometry.symbolOrigin(plan.scene.code.size);
  final keep = logoKeepOut(plan.scene.code, rect, origin);
  final href = await pngDataUri(image);
  final img =
      '<image x="${at.left}" y="${at.top}" width="${at.width}" '
      'height="${at.height}" href="$href" xlink:href="$href"/>';
  final defs = StringBuffer()
    ..write('<mask id="qlogo" maskUnits="userSpaceOnUse">')
    ..write(logoShapeSvg(spec.shape, rect, spec.cornerRadius))
    ..writeAll(keep.map(_black))
    ..write('</mask>');
  if (tintFill == null) {
    return (defs.toString(), '<g mask="url(#qlogo)">$img</g>');
  }
  defs.write('<mask id="qtint" style="mask-type:alpha">$img</mask>');
  return (
    defs.toString(),
    '<g mask="url(#qlogo)"><rect x="${at.left}" y="${at.top}" '
        'width="${at.width}" height="${at.height}" $tintFill '
        'mask="url(#qtint)"/></g>',
  );
}

String _black(ui.Rect r) =>
    '<rect x="${r.left}" y="${r.top}" width="${r.width}" '
    'height="${r.height}" fill="#000"/>';
