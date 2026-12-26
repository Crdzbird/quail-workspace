import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/color_in_demo.dart';
import 'package:quail_gallery/src/features/craft_demo.dart';
import 'package:quail_gallery/src/features/feature_section.dart';
import 'package:quail_gallery/src/features/tiling_demo.dart';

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
  featureSection(
    48,
    'Colour-in codes',
    'QrColorInPage prints a light grid with a dot in each cell to colour '
        'and the finder patterns already filled. Once the dots are '
        'coloured it is a working code, and checkColoring reads a photo of '
        'the page and names any cell still to colour or coloured by '
        'mistake.',
    const ColorInDemo(),
  ),
  featureSection(
    58,
    'Tiling patterns',
    'tilePattern repeats codes as seamless fabric or wallpaper, in a '
        'square grid or a brick wall, with a decorated band between them. '
        'tileSvg writes it as an SVG pattern and tileRaster draws any '
        'turned crop of the roll; a crop 2.5 tiles across always holds a '
        'code that reads.',
    const TilingDemo(),
  ),
];
