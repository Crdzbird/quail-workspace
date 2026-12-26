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

/// A stable text key for every input that changes a scene, so widgets
/// rebuild geometry only when something relevant changes (R9).
String sceneKey({
  required String data,
  required EncodeOptions options,
  required QrStyle style,
  required QrLogo? logo,
  required bool autoRaiseEcc,
}) {
  final o = options;
  final s = style;
  final encode =
      '${o.ecc.index}|${o.minVersion}|${o.maxVersion}|${o.mask}|'
      '${o.boostEcc}|${o.eci.index}';
  final look =
      '${s.quietZone}|${_module(s.data)}|${s.timingAsData}|'
      '${_module(s.timing)}|${_eye(s.finderFrame)}|${_eye(s.finderBall)}|'
      '${_eye(s.alignmentFrame)}|${_eye(s.alignmentBall)}|'
      '${_shape(s)}|${s.decorationSeed}';
  final l = logo;
  final mark = l == null
      ? '-'
      : '${l.share}|${l.width}|${l.height}|${l.shape.index}|'
            '${l.cornerRadius}|'
            '${l.padding}|${l.centerX}|${l.centerY}|${l.budget}|'
            '${l.keepAlignment}|$autoRaiseEcc|${l.artwork?.hashCode}';
  return '$encode#$look#$mark#$data';
}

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
