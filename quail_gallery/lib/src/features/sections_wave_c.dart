import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/copy_demo.dart';
import 'package:quail_gallery/src/features/curved_demo.dart';
import 'package:quail_gallery/src/features/feature_section.dart';
import 'package:quail_gallery/src/features/image_strip.dart';
import 'package:quail_gallery/src/features/nested_demo.dart';

/// Sections of the second wave of the roadmap: curved and angled codes,
/// nested codes and copy detection.
List<Widget> waveCSections() => [
  featureSection(
    37,
    'Curved and angled codes',
    'warpCode pre-warps a code for a bottle or a cup, or stretches it for '
        'a floor seen at a low angle, so that it looks square from where it '
        'is seen; cameraView shows what a phone there would see.',
    imageStrip(curvedViews(), height: 140),
  ),
  featureSection(
    38,
    'Nested codes',
    'nestCodes puts a small code in the centre of a big one, cleared '
        'through the logo solver: phones read the big link from far away '
        'and the small one up close. QuailNestedCode draws it.',
    nestedDemo(),
  ),
  featureSection(
    46,
    'Copy detection',
    'copyProtect fills the logo area with fine noise seeded from a secret; '
        'checkCopy finds the code in a photo and scores how well the noise '
        'survived, which a photocopy blurs. Tuned on simulation only.',
    imageStrip(copyViews(), height: 140),
  ),
];
