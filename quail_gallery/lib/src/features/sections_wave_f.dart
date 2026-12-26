import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/craft_demo.dart';
import 'package:quail_gallery/src/features/feature_section.dart';

/// Sections of the final round's features built for crafts and print:
/// 47, 48 and 58.
List<Widget> waveFSections() => [
  featureSection(
    47,
    'Craft patterns',
    'brickPlan, stitchChart and blockCsv turn a code into build plans: '
        'toy brick plates with a parts list, a cross-stitch chart with '
        'its thread and finished size, and a grid for block games. Each '
        'has a preview of how it looks built, which quail reads back.',
    const CraftDemo(),
  ),
];
