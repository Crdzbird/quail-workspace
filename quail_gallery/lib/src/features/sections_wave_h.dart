import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/card_demo.dart';
import 'package:quail_gallery/src/features/feature_section.dart';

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
];
