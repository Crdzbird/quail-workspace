import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/feature_section.dart';
import 'package:quail_gallery/src/features/grading_demo.dart';
import 'package:quail_gallery/src/features/micro_demo.dart';
import 'package:quail_gallery/src/features/picture_demo.dart';

/// Sections of the last features of the roadmap, 27 on.
List<Widget> lastSections() => [
  featureSection(
    27,
    'Code designer',
    'QuailDesigner gives an app its own code designer: preset shapes and '
        'palettes, the payload icon, and a verdict that renders and reads '
        'the code after every change.',
    const QuailDesigner(data: 'https://pub.dev/packages/quail'),
  ),
  featureSection(
    28,
    'Web component',
    'quail_element brings the same WebAssembly core to any web page as a '
        '<quail-code> element and a JavaScript API, with no framework.',
    const SelectableText(
      '<quail-code data="https://example.com" shape="circle" scale="0.9" '
      'eye="squircle" color="#3b0d4c"></quail-code>',
      style: TextStyle(fontFamily: 'monospace', fontSize: 12),
    ),
  ),
  featureSection(
    29,
    'Print grading',
    'gradePrint grades a photo of a printed code A to F on the ISO/IEC '
        '15415 parameters a photo can show: contrast, modulation, axial '
        'non-uniformity, unused error correction and pattern damage.',
    gradingDemo(),
  ),
  featureSection(
    30,
    'Micro QR and rMQR',
    'encodeMicro and QuailMicroCode make Micro QR codes, M1 to M4, for '
        'tiny labels; the reader now reads Micro QR and rectangular rMQR '
        'codes too.',
    microDemo(),
  ),
  featureSection(
    31,
    'Picture codes',
    'pictureCode draws a photo or illustration into the modules as a '
        'halftone, keeping each module centre where scanners look, and '
        'reads every result back, sharp and blurred, before it is shown.',
    pictureDemo(),
  ),
];
