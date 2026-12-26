import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/sections_final.dart';
import 'package:quail_gallery/src/features/sections_last.dart';
import 'package:quail_gallery/src/features/sections_look.dart';
import 'package:quail_gallery/src/features/sections_make.dart';
import 'package:quail_gallery/src/features/sections_scan.dart';
import 'package:quail_gallery/src/features/sections_wave.dart';

/// The features of the roadmap to 1.0 (`docs/roadmap-1.0.md`), all
/// three rounds, that have no tab of their own, one section each.
Widget featuresPage() => ListView(
  padding: const EdgeInsets.all(16),
  children: [
    ...lookSections(),
    ...scanSections(),
    ...makeSections(),
    ...lastSections(),
    ...waveSections(),
    ...finalSections(),
  ],
);
