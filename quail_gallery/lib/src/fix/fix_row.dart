import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/fix/fix_samples.dart';
import 'package:quail_gallery/src/showcase/labelled_code.dart';

const _white = Color(0xFFFFFFFF);

QuailCode _code(String data, QrStyle style, Color color) => QuailCode(
  data: data,
  encodeOptions: const EncodeOptions(ecc: EccLevel.quartile),
  style: style,
  brushes: QuailBrushes(foreground: SolidBrush(color)),
);

String _ratio(Color c) => contrastRatio(c, _white).toStringAsFixed(1);

String _contrastText(Color from, Color to) =>
    'colour: contrast ${_ratio(from)} to ${_ratio(to)}';

/// One risky look next to the look `QrStyleFixer` and `fixContrast` make
/// of it, with every change in words (ADR 0033).
Widget fixRow(FixSample sample) {
  final data = 'https://example.com/fix/${sample.name.length}';
  final code = const QrEncoder(options: EncodeOptions(ecc: EccLevel.quartile))
      .encode(data);
  final fix = QrStyleFixer(code: code).fix(sample.style);
  final color = fixContrast(sample.color, _white);
  final changes = [
    for (final c in fix.changes) c.description,
    if (color != sample.color) _contrastText(sample.color, color),
  ];
  return Wrap(
    spacing: 16,
    runSpacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      labelledCode(
        '${sample.name}: before',
        _code(data, sample.style, sample.color),
      ),
      labelledCode('after', _code(data, fix.style, color)),
      SizedBox(
        width: 320,
        child: Text(
          changes.isEmpty ? 'Nothing to fix.' : changes.join('\n'),
          style: const TextStyle(fontSize: 12, height: 1.5),
        ),
      ),
    ],
  );
}
