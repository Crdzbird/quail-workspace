import 'package:quail_flutter/quail_flutter.dart';

/// A pattern with the name the gallery shows under it.
typedef NamedPattern = (String, QrPattern);

const Map<String, double> _pitches = {'1/4': 0.25, '1/3': 1 / 3, '1/2': 0.5};

/// Every style with the defaults: pitch 1/4, light 0.12, dark 1.05 and
/// solid finders, inside the safe envelope.
List<NamedPattern> patternStyles() => [
  for (final s in QrPatternStyle.values) (s.name, QrPattern(style: s)),
];

/// Every style at a pitch of 1/4, 1/3 and 1/2 module.
List<NamedPattern> patternPitches() => [
  for (final s in QrPatternStyle.values)
    for (final MapEntry(key: name, value: pitch) in _pitches.entries)
      ('${s.name} $name', QrPattern(style: s, pitch: pitch)),
];

/// Dark coverage from 0.8 (white gaps inside dark modules) to 1.2.
List<NamedPattern> patternDarks() => [
  for (final s in [
    QrPatternStyle.spiral,
    QrPatternStyle.waveLines,
    QrPatternStyle.halftone,
  ])
    for (final dark in [0.8, 0.9, 1.05, 1.2])
      ('${s.name} dark $dark', QrPattern(style: s, dark: dark)),
];

/// Light coverage from none (light modules empty) to wide hairlines.
List<NamedPattern> patternLights() => [
  for (final s in [QrPatternStyle.concentric, QrPatternStyle.mandala])
    for (final light in [0.0, 0.12, 0.25, 0.4])
      ('${s.name} light $light', QrPattern(style: s, light: light)),
];

/// Every style running through the finder patterns too.
List<NamedPattern> patternFinders() => [
  for (final s in QrPatternStyle.values)
    (
      '${s.name} patterned finders',
      QrPattern(style: s, patternedFinders: true),
    ),
];
