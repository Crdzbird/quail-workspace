import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/lab/lab_colours.dart';
import 'package:quail_gallery/src/lab/lab_model.dart';

const _logo =
    '  logo: QuailLogo(image: logo, spec: QrLogo.share(0.2, '
    'shape: LogoShape.circle)),';

String _n(double v) => v.toStringAsFixed(2);

String _radii(LabModel m) {
  if (m.frame != EyeShape.rounded || m.frameRadius == 0) {
    return '';
  }
  final r = _n(m.frameRadius);
  return ', radii: CornerRadii(topLeft: $r, topRight: $r, '
      'bottomRight: $r, bottomLeft: $r)';
}

String _outline(String name) => switch (name) {
  'squircle' => 'QrSilhouette.squircle()',
  'hexagon' => 'QrSilhouette.polygon(6)',
  'speech bubble' => 'QrSilhouette.speechBubble',
  _ => 'QrSilhouette.$name',
};

String? _pattern(LabModel m) {
  final style = m.style;
  if (style == null) {
    return null;
  }
  final parts = [
    'style: QrPatternStyle.${style.name}',
    if (m.pitch != 0.25) 'pitch: ${_n(m.pitch)}',
    if (m.light != 0.12) 'light: ${_n(m.light)}',
    if (m.dark != 1.05) 'dark: ${_n(m.dark)}',
    if (m.patternedFinders) 'patternedFinders: true',
  ];
  return 'pattern: QrPattern(${parts.join(', ')})';
}

String _brushes(LabColours c) => switch (c) {
  LabColours.solid => 'SolidBrush(Color(0xFF1A237E))',
  LabColours.gradient =>
    'LinearGradientBrush(colors: [Color(0xFF283593), Color(0xFFC2185B)])',
  LabColours.palette => 'PaletteBrush(labPalette)',
  LabColours.darkPage => 'SolidBrush(Color(0xFFFFFFFF))',
};

/// The Dart call that draws the lab's code.
String labSnippet(LabModel m, String data) {
  final style = [
    ?_pattern(m),
    'data: ModuleStyle(shape: ModuleShape.circle, scale: 0.85)',
    'finderFrame: EyeStyle(shape: EyeShape.${m.frame.name}${_radii(m)})',
    'finderBall: EyeStyle(shape: EyeShape.${m.ball.name})',
    if (m.outline != 'square') 'silhouette: ${_outline(m.outline)}',
    if (m.outline != 'square') 'silhouetteFit: SilhouetteFit.${m.fit.name}',
    if (m.decoration == DecorationPattern.rings)
      'decoration: DecorationPattern.rings',
    if (m.decoration == DecorationPattern.rings && m.ringBand != 4)
      'ringBand: ${m.ringBand}',
    if (m.colours == LabColours.palette) 'paletteSize: 4',
  ];
  return [
    'QuailCode(',
    "  data: '$data',",
    '  style: QrStyle(',
    for (final line in style) '    $line,',
    '  ),',
    '  brushes: QuailBrushes(foreground: ${_brushes(m.colours)}),',
    if (m.colours == LabColours.darkPage)
      '  background: QuailBackground(brush: SolidBrush(Color(0xFF212121))),',
    if (m.logo) _logo,
    ')',
  ].join('\n');
}
