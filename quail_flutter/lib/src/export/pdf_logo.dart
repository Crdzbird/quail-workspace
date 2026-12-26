import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:quail/quail.dart';
import 'package:quail_flutter/src/export/export_plan.dart';
import 'package:quail_flutter/src/export/logo_mask.dart';
import 'package:quail_flutter/src/export/pdf_objects.dart';
import 'package:quail_flutter/src/export/pdf_path.dart';

String _shape(QrLogo spec, ui.Rect r) => switch (spec.shape) {
  LogoShape.rect => '${r.left} ${r.top} ${r.width} ${r.height} re ',
  LogoShape.roundedRect => pdfRoundRect(r, spec.cornerRadius * 1024),
  LogoShape.circle => pdfRoundRect(
    ui.Rect.fromCircle(center: r.center, radius: r.shortestSide / 2),
    r.shortestSide / 2,
  ),
};

/// Adds the logo of [plan] to [objects] as an RGB image with its alpha as
/// a soft mask, in [tint] (red, green, blue, 0 to 255) when given, and
/// returns its resource entry and drawing operators (ADR 0051).
Future<(String, String)> pdfLogo(
  PdfObjects objects,
  ExportPlan plan,
  QrLogo spec, {
  (int, int, int)? tint,
}) async {
  final image = plan.logo;
  final rect = plan.scene.logoRect;
  if (image == null || rect == null) {
    return ('', '');
  }
  final data = await image.toByteData(
    format: ui.ImageByteFormat.rawStraightRgba,
  );
  final rgba = data!.buffer.asUint8List();
  final count = image.width * image.height;
  final rgb = Uint8List(count * 3);
  final alpha = Uint8List(count);
  for (var i = 0; i < count; i++) {
    rgb[3 * i] = tint?.$1 ?? rgba[4 * i];
    rgb[3 * i + 1] = tint?.$2 ?? rgba[4 * i + 1];
    rgb[3 * i + 2] = tint?.$3 ?? rgba[4 * i + 2];
    alpha[i] = rgba[4 * i + 3];
  }
  final size = '/Width ${image.width} /Height ${image.height}';
  final mask = objects.add(
    '<< /Type /XObject /Subtype /Image $size /ColorSpace /DeviceGray '
    '/BitsPerComponent 8 >>',
    alpha,
  );
  final n = objects.add(
    '<< /Type /XObject /Subtype /Image $size /ColorSpace /DeviceRGB '
    '/BitsPerComponent 8 /SMask $mask 0 R >>',
    rgb,
  );
  final at = containRect(rect, image.width, image.height);
  final origin = plan.geometry.symbolOrigin(plan.scene.code.size);
  final keep = logoKeepOut(plan.scene.code, rect, origin);
  final g = plan.geometry;
  final outside = StringBuffer('0 0 ${g.width} ${g.height} re ');
  for (final k in keep) {
    outside.write('${k.left} ${k.top} ${k.width} ${k.height} re ');
  }
  return (
    '/Im$n $n 0 R',
    'q ${_shape(spec, rect)}W n $outside W* n '
        '${at.width} 0 0 ${-at.height} ${at.left} ${at.bottom} cm /Im$n Do Q ',
  );
}
