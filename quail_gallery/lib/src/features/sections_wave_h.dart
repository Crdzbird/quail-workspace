import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/card_demo.dart';
import 'package:quail_gallery/src/features/diff_demo.dart';
import 'package:quail_gallery/src/features/feature_section.dart';
import 'package:quail_gallery/src/features/restore_demo.dart';
import 'package:quail_gallery/src/features/xray_demo.dart';

/// Sections of the final round's features 50 and 54 to 56.
List<Widget> waveHSections() => [
  featureSection(
    50,
    'Phone test card',
    'testCardPdf and testCardSvg print a chart whose codes get smaller, '
        'fainter, more blurred and more styled; each payload names its '
        'cell, and QrCardLimits turns the payloads a phone read into the '
        'smallest module, lowest contrast and most blur it can handle.',
    const CardDemo(),
  ),
  featureSection(
    54,
    'Code restoration',
    'restoreCode reads a photo of a damaged code, re-encodes its payload '
        'at the same version, level and mask, and keeps the encoding that '
        'matches the photo best, so the reprint is identical to the '
        'original module for module.',
    const RestoreDemo(),
  ),
  featureSection(
    55,
    'X-ray view',
    'QuailXray paints what every module is for: finders, separators, '
        'timing and alignment patterns, format and version information, '
        'and data and error correction codewords coloured by block, with '
        'their placement order and the mask, from the QrXray model.',
    const XrayDemo(),
  ),
  featureSection(
    56,
    'Code diff',
    'QrCodeDiff lists the modules that changed between two codes, such '
        'as two printings of a menu, and QuailCodeDiff highlights them; '
        'checkProof samples a photo of a printed proof module by module '
        'and lists where it differs from the code it should show.',
    const DiffDemo(),
  ),
];
