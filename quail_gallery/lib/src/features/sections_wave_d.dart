import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/anchor_demo.dart';
import 'package:quail_gallery/src/features/doctor_demo.dart';
import 'package:quail_gallery/src/features/feature_section.dart';
import 'package:quail_gallery/src/features/sticker_demo.dart';

/// Sections of the second wave's features 39 to 41.
List<Widget> waveDSections() => [
  featureSection(
    39,
    'Scan doctor',
    'diagnoseScan explains why a photo of a code fails to read, or how '
        'close it is to failing: it measures the symbol, tries changes '
        'that make the photo read, and ranks what it found, each with a '
        'plain fix.',
    doctorDemo(),
  ),
  featureSection(
    40,
    'Anchored overlays',
    'QuailAnchor pins a widget onto the code in the live camera view: a '
        'perspective matrix from the four corners the reader reports, '
        'smoothed across frames, so the widget tilts and moves with the '
        'code.',
    const AnchorDemo(),
  ),
  featureSection(
    41,
    'Sticker-swap warning',
    'QrStickerCheck warns when a code seems stuck over another one, a '
        'common phishing trick: another code or a stray finder pattern '
        'nearby, a shadow or an edge inside the quiet zone, a break in '
        'the surroundings. Tuned on synthetic images only.',
    stickerDemo(),
  ),
];
