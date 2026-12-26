import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/feature_section.dart';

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
];
