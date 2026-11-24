import 'package:quail/src/api/layer_role.dart';
import 'package:quail/src/api/qr_export_options.dart';
import 'package:quail/src/api/qr_linear_gradient.dart';
import 'package:quail/src/random/qr_fill_mode.dart';
import 'package:quail/src/random/qr_random_look.dart';

const List<LayerRole> _eyes = [
  LayerRole.finderFrame,
  LayerRole.finderBall,
  LayerRole.alignmentFrame,
  LayerRole.alignmentBall,
];

/// Export options for a random look (ADR 0027, ADR 0028).
extension QrRandomLookExport on QrRandomLook {
  /// SVG and PDF options in this look's colours: its fill (solid, palette
  /// or linear gradient), its eye colour and its background, as
  /// quail_flutter paints them.
  QrExportOptions exportOptions({String title = '', String description = ''}) {
    final c = colors;
    return QrExportOptions(
      foreground: c.fills.first,
      fills: {for (final role in _eyes) role: c.eyes},
      background: c.background,
      palette: c.mode == QrFillMode.palette ? c.fills : const [],
      gradient: c.mode == QrFillMode.linearGradient
          ? QrLinearGradient(colors: c.fills, angle: c.angle)
          : null,
      title: title,
      description: description,
    );
  }
}
