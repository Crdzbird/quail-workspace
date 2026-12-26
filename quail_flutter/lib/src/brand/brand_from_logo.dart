import 'package:flutter/painting.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/brand/dominant_colors.dart';
import 'package:quail_flutter/src/brand/logo_sample.dart';
import 'package:quail_flutter/src/brand/quail_brand.dart';
import 'package:quail_flutter/src/brush/linear_gradient_brush.dart';
import 'package:quail_flutter/src/brush/solid_brush.dart';
import 'package:quail_flutter/src/contrast/fix_contrast.dart';
import 'package:quail_flutter/src/display/resolve_image.dart';
import 'package:quail_flutter/src/presets/preset_styles.dart';
import 'package:quail_flutter/src/widget/quail_background.dart';
import 'package:quail_flutter/src/widget/quail_brushes.dart';
import 'package:quail_flutter/src/widget/quail_logo.dart';

double _hue(Color c) => HSVColor.fromColor(c).hue;

bool _apart(Color a, Color b) {
  final d = (_hue(a) - _hue(b)).abs();
  return (d > 180 ? 360 - d : d) >= 30;
}

String _shapes(double fill) =>
    fill >= 0.9 ? 'connected' : (fill >= 0.7 ? 'rounded' : 'dots');

/// A full look made from [image] (ADR 0052): its strongest colour and the
/// next one of a clearly different hue become a gradient, darkened until
/// it reaches 4.5:1 on a ground tinted with the first; angular logos get
/// connected shapes, rounded ones rounded shapes and sparse ones dots; the
/// logo sits in the middle at [share] of the width, wrapped by the code.
Future<QuailBrand> brandFromLogo(
  ImageProvider image, {
  double share = 0.24,
}) async {
  final decoded = (await resolveImage(image))!;
  final sample = await sampleLogo(decoded);
  final palette = dominantColors(sample.colors);
  final primary = palette.firstOrNull ?? const Color(0xFF1B1F24);
  final accent =
      palette.skip(1).where((c) => _apart(c, primary)).firstOrNull ??
      Color.lerp(primary, const Color(0xFF000000), 0.35)!;
  final ground = Color.lerp(const Color(0xFFFFFFFF), primary, 0.06)!;
  final shapes = _shapes(sample.fill);
  return QuailBrand(
    palette: palette,
    shapes: shapes,
    style: presetStyles[shapes]!,
    brushes: QuailBrushes(
      foreground: LinearGradientBrush(
        colors: [fixContrast(primary, ground), fixContrast(accent, ground)],
      ),
    ),
    background: QuailBackground(brush: SolidBrush(ground)),
    logo: QuailLogo(
      image: image,
      spec: QrLogo.share(
        share,
        aspect: sample.aspect,
        shape: sample.fill < 0.8 ? LogoShape.circle : LogoShape.roundedRect,
      ),
    ),
  );
}
