import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/display_demo.dart';
import 'package:quail_gallery/src/features/feature_section.dart';

/// The features of the roadmap to 1.0 (`docs/roadmap-1.0.md`) that have no
/// tab of their own, one section each.
Widget featuresPage() => ListView(
  padding: const EdgeInsets.all(16),
  children: [
    featureSection(
      2,
      'Display mode',
      'QuailDisplay shows a code to be scanned from a screen; codePng gives '
          'the PNG for a share sheet.',
      displayDemo(),
    ),
  ],
);
