import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/eco_demo.dart';
import 'package:quail_gallery/src/features/feature_section.dart';
import 'package:quail_gallery/src/features/fingerprint_demo.dart';
import 'package:quail_gallery/src/features/tactile_demo.dart';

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
  featureSection(
    34,
    'Tactile codes',
    'tactileStl makes a 3D-printable code with a Grade 1 braille label '
        'under it, domed dots of standard size, and a raised bar where the '
        'label starts, so blind people can find a code and know what it '
        'is.',
    tactileDemo(),
  ),
];
