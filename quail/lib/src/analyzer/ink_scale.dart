import 'package:quail/src/analyzer/qr_analyzer.dart';
import 'package:quail/src/analyzer/qr_scan_check.dart';
import 'package:quail/src/analyzer/style_copy.dart';
import 'package:quail/src/api/qr_renderer.dart';
import 'package:quail/src/api/qr_style.dart';
import 'package:quail/src/api/style_types.dart';
import 'package:quail/src/reference/qr_code.dart';

bool _inkOk(QrCode code, QrStyle style) => const QrAnalyzer()
    .analyze(code, geometry: QrRenderer(style: style).geometry(code))
    .reasons
    .where((r) => r.check == QrScanCheck.ink)
    .every((r) => r.margin >= 500);

/// [style] with its data modules scaled up a tenth at a time until the
/// analyzer judges their ink ok on [code], keeping only scales [allowed]
/// accepts (ADR 0033). Null when the ink is already ok, a pattern draws
/// the modules, or no scale helps.
QrStyle? inkScaled(
  QrCode code,
  QrStyle style,
  bool Function(QrStyle candidate) allowed,
) {
  if (style.pattern != null || _inkOk(code, style)) {
    return null;
  }
  final m = style.data;
  for (var tenth = (m.scale * 10).floor() + 1; tenth <= 10; tenth++) {
    final candidate = restyle(
      style,
      data: ModuleStyle(shape: m.shape, scale: tenth / 10, radius: m.radius),
    );
    if (allowed(candidate) && _inkOk(code, candidate)) {
      return candidate;
    }
  }
  return null;
}
