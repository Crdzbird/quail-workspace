import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/compressed_demo.dart';
import 'package:quail_gallery/src/features/feature_section.dart';

/// Sections of the second wave features built together: 35, 36 and 42.
List<Widget> waveBSections() => [
  featureSection(
    35,
    'Compressed payloads',
    'compressPayload packs text, JSON, contacts and Wi-Fi codes with '
        'built-in dictionaries behind a fallback link, so other scanners '
        'still open a page; quail reads the data back directly.',
    compressedDemo(),
  ),
];
