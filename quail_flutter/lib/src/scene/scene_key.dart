import 'package:quail/quail.dart';

String _module(ModuleStyle m) => '${m.shape.index},${m.scale},${m.radius}';

String _shape(QrStyle s) =>
    '${s.silhouette.kind.index},${s.silhouette.param},'
    '${Object.hashAll(s.silhouette.points)},${s.silhouetteFit.index},'
    '${s.silhouette.placement.index},${s.outerPadding},'
    '${s.decoration.index},${s.ringBand},${s.paletteSize},${s.paletteSeed},'
    '${_pattern(s.pattern)}';

String _pattern(QrPattern? p) => p == null
    ? '-'
    : '${p.style.index},${p.pitch},${p.light},${p.dark},${p.patternedFinders}';

String _eye(EyeStyle e) =>
    '${e.shape.index},${e.radii.values.join('/')},${e.mirror}';

/// A key for every input that changes a scene, equal exactly when two
/// scenes would be equal, so widgets rebuild geometry only when something
/// relevant changes (R9).
Object sceneKey({
  required String data,
  required EncodeOptions options,
  required QrStyle style,
  required QrLogo? logo,
  required bool autoRaiseEcc,
}) => (data, options, style, logo, autoRaiseEcc);

/// A key for the style of one layer, equal when two scenes of the same
/// version draw that layer identically.
String layerStyleKey(QrStyle s, LayerRole role) {
  final frame = '${s.quietZone}|${_shape(s)}|${s.timingAsData}';
  final look = switch (role) {
    LayerRole.data ||
    LayerRole.decoration ||
    LayerRole.decorationEdge => _module(s.data),
    LayerRole.timing => _module(s.timing),
    LayerRole.finderFrame => _eye(s.finderFrame),
    LayerRole.finderBall => _eye(s.finderBall),
    LayerRole.alignmentFrame => _eye(s.alignmentFrame),
    LayerRole.alignmentBall => _eye(s.alignmentBall),
    LayerRole.outline => '',
  };
  return '$frame#$look';
}
