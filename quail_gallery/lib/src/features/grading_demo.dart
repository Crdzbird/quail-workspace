import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

FrameView _print({int dark = 0, int light = 255, double stretch = 1}) {
  final code = const QrEncoder().encode('https://example.com/grade');
  final r = const QrRenderer().geometry(code).rasterize(8);
  final w = (r.width * stretch).round();
  final px = Uint8List(w * r.height);
  for (var y = 0; y < r.height; y++) {
    for (var x = 0; x < w; x++) {
      px[y * w + x] = r.gray[y * r.width + (x / stretch).floor()] < 128
          ? dark
          : light;
    }
  }
  return FrameView(pixels: px, width: w, height: r.height);
}

TableRow _row(String name, QrPrintGrade g) => TableRow(
  children: [
    Text('$name  '),
    Text(
      '${g.overall.letter}  ',
      style: const TextStyle(fontWeight: FontWeight.bold),
    ),
    Text(
      'contrast ${g.contrastGrade.letter}, '
      'modulation ${g.modulationGrade.letter}, '
      'axial ${g.axialGrade.letter}, '
      'unused correction ${g.unusedEccGrade.letter}, '
      'patterns ${g.patternGrade.letter}',
    ),
  ],
);

/// Grades of simulated prints: clean, grey on grey, stretched and faded.
Widget gradingDemo() => Table(
  defaultColumnWidth: const IntrinsicColumnWidth(),
  children: [
    _row('clean', gradePrint(_print())),
    _row('grey ink on grey paper', gradePrint(_print(dark: 90, light: 200))),
    _row('stretched 10%', gradePrint(_print(stretch: 1.1))),
    _row('faded', gradePrint(_print(dark: 150, light: 230))),
  ],
);
