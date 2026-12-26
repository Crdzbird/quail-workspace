import 'package:quail_flutter/src/brush/qr_brush.dart';
import 'package:quail_flutter/src/contrast/contrast_guard.dart';
import 'package:quail_flutter/src/widget/quail_background.dart';
import 'package:quail_flutter/src/widget/quail_brushes.dart';

/// The worst contrast between a code's fills and its background brush,
/// whether the fills are lighter than the background, and whether a brush
/// could not be measured (images, shaders).
typedef SceneContrast = ({double? ratio, bool inverted, bool unmeasured});

double _luminance(QrBrush brush) =>
    brush.colors.fold<double>(0, (sum, c) => sum + c.computeLuminance()) /
    brush.colors.length;

/// Measures [brushes] against [background]'s brush.
SceneContrast sceneContrast(QuailBrushes brushes, QuailBackground background) {
  final back = background.brush;
  double? worst;
  var unmeasured = back.colors.isEmpty;
  var inverted = false;
  for (final fill in [brushes.foreground, ...brushes.fills.values]) {
    final report = brushContrast(fill, back);
    unmeasured = unmeasured || report == null;
    if (report != null && (worst == null || report.ratio < worst)) {
      worst = report.ratio;
    }
    inverted =
        inverted || (report != null && _luminance(fill) > _luminance(back));
  }
  return (ratio: worst, inverted: inverted, unmeasured: unmeasured);
}
