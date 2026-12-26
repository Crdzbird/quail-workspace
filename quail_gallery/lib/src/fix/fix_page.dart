import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/fix/fix_row.dart';
import 'package:quail_gallery/src/fix/fix_samples.dart';
import 'package:quail_gallery/src/fix/print_panel.dart';

/// Risky looks next to their fixes, and the print size calculator
/// (ADR 0033).
Widget fixPage() {
  final code = const QrEncoder(options: EncodeOptions(ecc: EccLevel.quartile))
      .encode('https://example.com/print');
  return ListView(
    padding: const EdgeInsets.all(16),
    children: [
      PrintPanel(modules: code.size + 8.0),
      const Divider(height: 32),
      for (final sample in fixSamples) ...[
        fixRow(sample),
        const SizedBox(height: 24),
      ],
    ],
  );
}
