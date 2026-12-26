import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/painting.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/brush/palette_brush.dart';
import 'package:quail_flutter/src/brush/solid_brush.dart';
import 'package:quail_flutter/src/export/export_plan.dart';
import 'package:quail_flutter/src/export/pdf_logo.dart';
import 'package:quail_flutter/src/export/pdf_objects.dart';
import 'package:quail_flutter/src/export/pdf_paints.dart';
import 'package:quail_flutter/src/export/pdf_path.dart';
import 'package:quail_flutter/src/widget/quail_code.dart';

(int, int, int) _bytes(Color c) =>
    ((c.r * 255).round(), (c.g * 255).round(), (c.b * 255).round());

/// [code] as a one page vector PDF (ADR 0051), [modulePoints] points per
/// module: background, every layer in its brush (linear and radial
/// gradients as shadings) and the logo as an image with its transparency.
/// Alpha in colours, motion and background images are left out; a tinted
/// logo takes the first colour of the data brush.
Future<Uint8List> codePdf(
  QuailCode code, {
  double modulePoints = 4,
  String title = '',
}) async {
  final plan = await planExport(code);
  final g = plan.geometry;
  final s = modulePoints / 1024;
  final height = g.height * s;
  final matrix = '$s 0 0 ${-s} 0 $height';
  final objects = PdfObjects();
  final paints = PdfPaints(objects, matrix);
  final bounds = plan.scene.bounds;
  final ops = StringBuffer('q $matrix cm ');
  final bg = code.background;
  final outline = g.outline;
  ops
    ..write('${paints.fill(bg.brush, bounds)} ')
    ..write(
      bg.shape == QrBackgroundShape.outline && outline != null
          ? '${pdfSubpaths(outline).join()}f* '
          : '${pdfRoundRect(bounds, bg.cornerRadius * 1024)}f ',
    );
  for (final layer in g.layers) {
    final brush = code.brushes.fillOf(layer.role);
    final op = layer.nonZero ? 'f' : 'f*';
    final parts = pdfSubpaths(layer);
    if (layer.palette && brush is PaletteBrush && brush.colors.isNotEmpty) {
      for (var i = 0; i < parts.length; i++) {
        final c = brush.colors[layer.groups[i] % brush.colors.length];
        ops.write('${paints.fill(SolidBrush(c), bounds)} ${parts[i]}$op ');
      }
      continue;
    }
    ops.write('${paints.fill(brush, bounds)} ${parts.join()}$op ');
  }
  final logo = code.logo;
  var images = '';
  if (logo != null) {
    final tint = code.brushes.fillOf(LayerRole.data).colors.firstOrNull;
    final (resource, drawing) = await pdfLogo(
      objects,
      plan,
      logo.spec,
      tint: logo.tint && tint != null ? _bytes(tint) : null,
    );
    images = resource;
    ops.write(drawing);
  }
  ops.write('Q');
  final content = objects.add('<< >>', latin1.encode(ops.toString()));
  final pages = objects.next + 1;
  final page = objects.add(
    '<< /Type /Page /Parent $pages 0 R /MediaBox [0 0 ${g.width * s} '
    '$height] /Contents $content 0 R /Resources << /Pattern << '
    '${paints.resources} >> /XObject << $images >> >> >>',
  );
  objects.add('<< /Type /Pages /Kids [$page 0 R] /Count 1 >>');
  final root = objects.add('<< /Type /Catalog /Pages $pages 0 R >>');
  final info = objects.add('<< /Title ${pdfText(title)} /Producer (quail) >>');
  return objects.build(root, info);
}
