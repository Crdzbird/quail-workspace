import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/feature_section.dart';
import 'package:quail_gallery/src/features/layers_demo.dart';
import 'package:quail_gallery/src/features/stream_demo.dart';
import 'package:quail_gallery/src/features/watermark_demo.dart';

/// Sections of the second wave's last group of features, 43 on.
List<Widget> waveESections() => [
  featureSection(
    43,
    'Data streams',
    'QrDataStream sends a file from a screen to a camera as an endless '
        'series of codes, an LT fountain code: QuailDataStream shows the '
        'frames in a loop, and QrStreamReceiver rebuilds the file from any '
        'frames it reads, in any order, offline.',
    const StreamDemo(),
  ),
  featureSection(
    44,
    'Colour layers',
    'colorLayers puts three codes in one symbol: the first in brightness, '
        'which every scanner reads, and two more in the colour, which grey '
        'scanners never see and readColorLayers reads through the first '
        "one's module grid.",
    const LayersDemo(),
  ),
  featureSection(
    45,
    'Hidden watermark',
    'watermarkCode hides a few bytes in small corner notches on the dark '
        'modules, away from the centres scanners sample: the code reads as '
        'before, and readWatermark finds the message through the module '
        'grid, checked by a CRC.',
    const WatermarkDemo(),
  ),
];
