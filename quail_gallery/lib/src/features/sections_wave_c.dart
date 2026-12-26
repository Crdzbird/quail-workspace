import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/curved_demo.dart';
import 'package:quail_gallery/src/features/feature_section.dart';
import 'package:quail_gallery/src/features/image_strip.dart';

/// Sections of the second wave of the roadmap: curved and angled codes.
List<Widget> waveCSections() => [
  featureSection(
    37,
    'Curved and angled codes',
    'warpCode pre-warps a code for a bottle or a cup, or stretches it for '
        'a floor seen at a low angle, so that it looks square from where it '
        'is seen; cameraView shows what a phone there would see.',
    imageStrip(curvedViews(), height: 140),
  ),
];
