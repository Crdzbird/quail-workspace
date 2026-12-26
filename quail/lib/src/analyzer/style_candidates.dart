import 'package:quail/src/analyzer/qr_envelope_violation.dart';
import 'package:quail/src/analyzer/style_copy.dart';
import 'package:quail/src/api/corner_radii.dart';
import 'package:quail/src/api/eye_shape.dart';
import 'package:quail/src/api/module_shape.dart';
import 'package:quail/src/api/qr_style.dart';
import 'package:quail/src/api/style_types.dart';

const _square = EyeStyle();
const _rounded = CornerRadii(
  topLeft: 1.5,
  topRight: 1.5,
  bottomRight: 1.5,
  bottomLeft: 1.5,
);

double _cap(double v) => v > 1.5 ? 1.5 : v;

List<ModuleStyle> _modules(ModuleStyle m) => [
  switch (m.shape) {
    ModuleShape.barsHorizontal || ModuleShape.barsVertical => ModuleStyle(
      shape: m.shape,
      scale: m.scale < 0.5 ? 0.5 : m.scale,
      radius: m.radius,
    ),
    ModuleShape.chain || ModuleShape.chainFull => ModuleStyle(
      shape: m.shape,
      scale: m.scale.clamp(0.6, 0.8),
      radius: m.radius,
    ),
    _ => ModuleStyle(
      shape: m.shape,
      scale: m.scale < 0.8 ? 0.8 : m.scale,
      radius: m.radius,
    ),
  },
  const ModuleStyle(shape: ModuleShape.rounded, scale: 0.9),
  const ModuleStyle(),
];

List<EyeStyle> _frames(EyeStyle f) => [
  EyeStyle(
    shape: EyeShape.rounded,
    radii: CornerRadii(
      topLeft: _cap(f.radii.topLeft),
      topRight: _cap(f.radii.topRight),
      bottomRight: _cap(f.radii.bottomRight),
      bottomLeft: _cap(f.radii.bottomLeft),
    ),
    mirror: f.mirror,
  ),
  EyeStyle(shape: EyeShape.squircle, mirror: f.mirror),
  EyeStyle(shape: EyeShape.rounded, radii: _rounded, mirror: f.mirror),
  _square,
];

List<EyeStyle> _balls(EyeStyle b) => [
  EyeStyle(
    shape: switch (b.shape) {
      EyeShape.flower || EyeShape.petals => EyeShape.circle,
      EyeShape.dotted => EyeShape.circle,
      _ => EyeShape.square,
    },
    radii: b.radii,
    mirror: b.mirror,
  ),
  _square,
];

/// Styles that differ from [s] in the part [v] is about, smallest change
/// first (ADR 0033); empty for violations that are not about the style.
List<QrStyle> styleCandidates(QrEnvelopeViolation v, QrStyle s) => switch (v) {
  QrEnvelopeViolation.dataShape => switch (s.pattern) {
    final QrPattern p => [
      restyle(s, pattern: QrPattern(style: p.style)),
      restyle(s, noPattern: true),
    ],
    null => [for (final m in _modules(s.data)) restyle(s, data: m)],
  },
  QrEnvelopeViolation.timingShape => [
    for (final m in _modules(s.timing)) restyle(s, timing: m),
  ],
  QrEnvelopeViolation.finderShape => [
    for (final f in [s.finderFrame, ..._frames(s.finderFrame)])
      for (final b in [s.finderBall, ..._balls(s.finderBall)])
        restyle(s, finderFrame: f, finderBall: b),
  ],
  QrEnvelopeViolation.alignmentShape => [
    for (final f in [s.alignmentFrame, ..._frames(s.alignmentFrame)])
      for (final b in [s.alignmentBall, ..._balls(s.alignmentBall)])
        restyle(s, alignmentFrame: f, alignmentBall: b),
  ],
  QrEnvelopeViolation.quietZone => [
    restyle(s, quietZone: 2),
    restyle(s, quietZone: 4),
  ],
  _ => const [],
};
