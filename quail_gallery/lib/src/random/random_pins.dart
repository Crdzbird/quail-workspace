import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// The text the Random tab encodes.
const randomData = 'https://example.com/random';

/// The logo the Random tab draws when its logo switch is on.
const randomLogo = AssetImage('assets/logo.png');

/// Outlines the page can pin, by name.
final Map<String, QrSilhouette> pinOutlines = {
  'square': QrSilhouette.square,
  'circle': QrSilhouette.circle,
  'heart': QrSilhouette.heart,
  'star': QrSilhouette.star,
  'shield': QrSilhouette.shield,
  'hexagon': QrSilhouette.polygon(6),
};

/// The parts of a random look the page pins; null leaves a part free.
typedef RandomPins = ({
  QrRandomSafety safety,
  ModuleShape? shape,
  EyeShape? frame,
  String? outline,
  DecorationPattern? decoration,
  QrFillMode? mode,
  QrPatternStyle? pattern,
});

/// The options for [pins].
QrRandomOptions optionsOf(RandomPins pins) => QrRandomOptions(
  safety: pins.safety,
  moduleShapes: pins.shape == null ? null : [pins.shape!],
  eyeFrames: pins.frame == null ? null : [pins.frame!],
  outlines: pins.outline == null ? null : [pinOutlines[pins.outline]!],
  decorations: pins.decoration == null ? null : [pins.decoration!],
  colors: QrRandomColors(modes: pins.mode == null ? null : [pins.mode!]),
  patterns: pins.pattern == null ? null : [pins.pattern!],
);

/// The Dart call that makes the code the page shows.
String snippetOf(String data, int seed, RandomPins pins, {required bool logo}) {
  final parts = [
    if (pins.safety == QrRandomSafety.anything)
      'safety: QrRandomSafety.anything',
    if (pins.shape != null) 'moduleShapes: [ModuleShape.${pins.shape!.name}]',
    if (pins.frame != null) 'eyeFrames: [EyeShape.${pins.frame!.name}]',
    if (pins.outline != null) 'outlines: [QrSilhouette.${pins.outline}]',
    if (pins.decoration != null)
      'decorations: [DecorationPattern.${pins.decoration!.name}]',
    if (pins.mode != null)
      'colors: QrRandomColors(modes: [QrFillMode.${pins.mode!.name}])',
    if (pins.pattern != null)
      'patterns: [QrPatternStyle.${pins.pattern!.name}]',
  ];
  final options = parts.isEmpty
      ? ''
      : ',\n  options: QrRandomOptions(\n    ${parts.join(',\n    ')},\n  )';
  final image = logo ? ",\n  logo: AssetImage('assets/logo.png')" : '';
  return "'$data'.toRandomQuailCode(\n  seed: $seed$options$image,\n)";
}
