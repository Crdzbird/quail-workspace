import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/actions_demo.dart';
import 'package:quail_gallery/src/features/anywhere_demo.dart';
import 'package:quail_gallery/src/features/batch_demo.dart';
import 'package:quail_gallery/src/features/damage_demo.dart';
import 'package:quail_gallery/src/features/feature_section.dart';
import 'package:quail_gallery/src/features/payments_demo.dart';
import 'package:quail_gallery/src/features/simulate_demo.dart';

/// Sections of the features about scanning and content, 10 on.
List<Widget> scanSections() => [
  featureSection(
    10,
    'More symbologies',
    'This gallery is built with the formats define, so its scanner also '
        'reads Data Matrix, Aztec and PDF417. compiledFormats() says what '
        'a build reads: ${compiledFormats().map((f) => f.label).join(', ')}.',
    const SizedBox.shrink(),
  ),
  featureSection(
    11,
    'Batch scanning',
    'QrBatch keeps each code once with a count and times, and exports '
        'CSV that is safe to open in a spreadsheet; ScanBatch fills one '
        'from the scanner.',
    const BatchDemo(),
  ),
  featureSection(
    12,
    'Scan from anywhere',
    'scanImage reads any encoded image: a file, a drop, the clipboard or '
        'the share sheet. On the web, QuailWeb.pageImages() hands over '
        'images pasted into or dropped onto the page.',
    const AnywhereDemo(),
  ),
  featureSection(
    13,
    'Content actions',
    'actionsFor turns a scanned code into what to offer: open, call, '
        'join Wi-Fi, save a vCard or an iCalendar event. Links come with '
        'a safety preview that flags common phishing tricks.',
    actionsDemo(),
  ),
  featureSection(
    14,
    'Damage map',
    'QrDamageMap weighs every module: finders most, data by the share of '
        "its block's correction it uses. scratchTest blots a rendered code "
        'until it stops reading.',
    damageDemo(),
  ),
  featureSection(
    15,
    'Scan simulator',
    'simulateScan renders a code under blur, tilt, glare, dim light and '
        'distance, reads it as a live scanner would, and reports how far '
        'each condition can go.',
    const SimulateDemo(),
  ),
  featureSection(
    16,
    'Payment and device codes',
    'Builders and parsers for EMVCo merchant codes (Pix, PromptPay), UPI, '
        'Swiss QR-bills with their cross, and Matter pairing codes with the '
        'manual code.',
    paymentsDemo(),
  ),
];
