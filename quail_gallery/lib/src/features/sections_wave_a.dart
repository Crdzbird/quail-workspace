import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/eco_demo.dart';
import 'package:quail_gallery/src/features/feature_section.dart';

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
];
