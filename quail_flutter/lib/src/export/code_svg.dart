import 'package:quail/quail.dart';
import 'package:quail_flutter/src/brush/palette_brush.dart';
import 'package:quail_flutter/src/brush/qr_brush.dart';
import 'package:quail_flutter/src/brush/solid_brush.dart';
import 'package:quail_flutter/src/export/export_plan.dart';
import 'package:quail_flutter/src/export/svg_fill.dart';
import 'package:quail_flutter/src/export/svg_logo.dart';
import 'package:quail_flutter/src/export/svg_path_data.dart';
import 'package:quail_flutter/src/widget/quail_code.dart';

String _escape(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('"', '&quot;');

/// [code] as a self-contained SVG document (ADR 0051): its background,
/// every layer in its brush, gradients included, and its logo embedded as
/// a PNG, clipped and tinted as `QuailCode` draws it. Motion and
/// background images are left out.
Future<String> codeSvg(
  QuailCode code, {
  String title = '',
  int? widthPx,
}) async {
  final plan = await planExport(code);
  final g = plan.geometry;
  final bounds = plan.scene.bounds;
  final defs = StringBuffer();
  final body = StringBuffer();
  final fills = <QrBrush, String>{};
  String fill(QrBrush b) => fills[b] ??= () {
    final (attributes, definition) = svgFill(b, bounds, 'q${fills.length}');
    defs.write(definition ?? '');
    return attributes;
  }();

  final bg = code.background;
  final outline = g.outline;
  body.write(
    bg.shape == QrBackgroundShape.outline && outline != null
        ? '<path ${fill(bg.brush)} d="${subpathData(outline).join()}"/>'
        : '<rect width="${g.width}" height="${g.height}" '
              'rx="${bg.cornerRadius * 1024}" ${fill(bg.brush)}/>',
  );
  for (final layer in g.layers) {
    final brush = code.brushes.fillOf(layer.role);
    final rule = layer.nonZero ? 'nonzero' : 'evenodd';
    final parts = subpathData(layer);
    if (layer.palette && brush is PaletteBrush && brush.colors.isNotEmpty) {
      for (var i = 0; i < parts.length; i++) {
        final c = brush.colors[layer.groups[i] % brush.colors.length];
        body.write(
          '<path fill-rule="$rule" ${fill(SolidBrush(c))} '
          'd="${parts[i]}"/>',
        );
      }
      continue;
    }
    body.write('<path fill-rule="$rule" ${fill(brush)} d="${parts.join()}"/>');
  }
  final logo = code.logo;
  if (logo != null) {
    final (logoDefs, drawing) = await svgLogo(
      plan,
      logo.spec,
      tintFill: logo.tint ? fill(code.brushes.fillOf(LayerRole.data)) : null,
    );
    defs.write(logoDefs);
    body.write(drawing);
  }
  final width = widthPx == null ? '' : ' width="$widthPx"';
  return '<svg xmlns="http://www.w3.org/2000/svg" '
      'xmlns:xlink="http://www.w3.org/1999/xlink" '
      'viewBox="0 0 ${g.width} ${g.height}"$width role="img" '
      'aria-label="${_escape(title)}"><title>${_escape(title)}</title>'
      '<defs>$defs</defs>$body</svg>';
}
