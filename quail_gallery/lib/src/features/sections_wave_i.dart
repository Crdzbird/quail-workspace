import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/feature_section.dart';
import 'package:quail_gallery/src/features/overlay_demo.dart';
import 'package:quail_gallery/src/features/screen_demo.dart';
import 'package:quail_gallery/src/features/shares_demo.dart';

/// Sections of the final round's features 51 to 53.
List<Widget> waveISections() => [
  featureSection(
    51,
    'Shared-secret codes',
    'shareSecret splits a payload into codes by Shamir secret sharing over '
        'GF(256): any threshold of them restore it with combineShares, '
        'fewer reveal nothing, and a checksum and a tag catch a damaged or '
        'forged share.',
    const SharesDemo(),
  ),
  featureSection(
    52,
    'Overlay codes',
    'overlayCode splits a code into two transparent prints by visual '
        'cryptography: each is uniform noise alone, and stacked in register '
        'the dark modules turn black and readOverlay reads the code; half a '
        'subpixel off, nothing reads.',
    overlayDemo(),
  ),
  featureSection(
    53,
    'Invisible screen codes',
    'screenFrames makes two frames that average to flat grey in linear '
        'light; QuailScreenCode alternates them every display refresh, and '
        'a simulated rolling-shutter camera with a short exposure reads the '
        'code with readScreenCode. Simulated only, not tested on devices.',
    const ScreenDemo(),
  ),
];
