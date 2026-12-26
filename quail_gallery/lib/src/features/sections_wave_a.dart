import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/eco_demo.dart';
import 'package:quail_gallery/src/features/feature_section.dart';
import 'package:quail_gallery/src/features/fingerprint_demo.dart';

/// Sections of the first features of the second wave, 32 on.
List<Widget> waveASections() => [
  featureSection(
    32,
    'Eco codes',
    'ecoCode searches module shapes and scales for the look that uses the '
        'least ink while the analyzer still scores it safe with a margin, '
        'reads it back, and reports the saving against classic squares.',
    ecoDemo(),
  ),
  featureSection(
    33,
    'Fingerprint art',
    'fingerprintArt draws colours, module shape, eyes and gradient from a '
        'hash of the payload, so the same payload always looks the same '
        'and a swapped one looks different: a hint for people, not '
        'security.',
    fingerprintDemo(),
  ),
];
