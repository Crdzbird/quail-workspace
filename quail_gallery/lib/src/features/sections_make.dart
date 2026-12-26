import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/brand_demo.dart';
import 'package:quail_gallery/src/features/export_demo.dart';
import 'package:quail_gallery/src/features/feature_section.dart';
import 'package:quail_gallery/src/features/gif_demo.dart';
import 'package:quail_gallery/src/features/glyphs_demo.dart';
import 'package:quail_gallery/src/features/maker_demo.dart';
import 'package:quail_gallery/src/features/placement_demo.dart';
import 'package:quail_gallery/src/features/rotating_demo.dart';
import 'package:quail_gallery/src/features/split_demo.dart';
import 'package:quail_gallery/src/features/trust_demo.dart';

/// Sections of the features about making codes your own, 17 on.
List<Widget> makeSections() => [
  featureSection(
    17,
    'Custom shapes',
    'QrGlyph takes your own module and finder ball shapes, from polygons '
        'or a Flutter Path; check() says whether each keeps enough ink, a '
        'filled centre and its cell, and glyphSvg exports the result.',
    glyphsDemo(),
  ),
  featureSection(
    18,
    'Full exports',
    'codeSvg and codePdf write what QuailCode draws: background, every '
        'layer in its brush with gradients as real gradients, and the logo '
        'embedded with its clip and tint.',
    const ExportDemo(),
  ),
  featureSection(
    19,
    'Brand kit',
    'brandFromLogo reads a logo once and returns a whole look: its colours '
        'as a gradient fixed to 4.5:1, shapes that echo its outline, a '
        'tinted ground and the logo wrapped by the code.',
    brandDemo(),
  ),
  featureSection(
    20,
    'Smart placement',
    'placeCode finds the calmest, brightest square of a picture for a '
        'code, at least the size a poster read from a distance needs, and '
        'says when the code needs a light plate.',
    placementDemo(),
  ),
  featureSection(
    21,
    'Signed codes',
    'quail_trust signs payloads with Ed25519, as a link fragment or a last '
        'line that ordinary scanners ignore, and tells a scanner who made a '
        'code, or that it was changed or faked.',
    trustDemo(),
  ),
  featureSection(
    22,
    'Rotating ticket codes',
    'QrRotatingCode tags a payload with its time window and an HMAC, and '
        'QuailRotatingCode morphs to the next one on time, so screenshots '
        'expire within seconds.',
    rotatingDemo(),
  ),
  featureSection(
    23,
    'Split codes',
    'splitCodes spreads a long payload over up to 16 linked codes with '
        'structured append; QrSplitAssembler joins them in any order.',
    splitDemo(),
  ),
  featureSection(
    24,
    'Maker exports',
    'Merged module outlines as SVG or DXF in millimetres for laser cutting, '
        'vinyl and embroidery, and a closed STL of raised modules on a '
        'plate for 3D printing.',
    makerDemo(),
  ),
  featureSection(
    25,
    'CLI and label sheets',
    'quail_cli turns a CSV or a count into print-ready label sheets, PDF '
        'or SVG, with {column} and {n} fields and Avery templates.',
    const SelectableText(
      'dart run bin/quail.dart sheet --csv stock.csv --data '
      r"'https://example.com/item/{sku}' --text '{name}\nSKU {sku}' "
      '--template avery-l7160 --out stock.pdf',
      style: TextStyle(fontFamily: 'monospace', fontSize: 12),
    ),
  ),
  featureSection(
    26,
    'Motion exports',
    'codeGif records the reveal or a morph exactly as QuailCode animates '
        'it, as a looping GIF, and reads every frame back to say from '
        'which one it scans.',
    const GifDemo(),
  ),
];
