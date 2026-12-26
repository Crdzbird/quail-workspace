import 'package:quail/quail.dart';
import 'package:quail_cli/src/sheet_template.dart';

/// One label: the payload to encode and the text lines beside it.
typedef SheetLabel = ({String data, List<String> lines});

/// Where things go on a label of [t] with [lines] of text, in mm: the
/// padding, the code's side, the text's left edge and font size, and how
/// many characters fit a line. No text fits when `maxChars` is 0.
({double pad, double side, double textX, double font, int maxChars})
labelMetrics(SheetTemplate t, int lines) {
  final pad = t.labelHeight * 0.08 < 2 ? t.labelHeight * 0.08 : 2.0;
  final room = t.labelHeight - 2 * pad;
  final side = room < t.labelWidth - 2 * pad ? room : t.labelWidth - 2 * pad;
  final textX = 2 * pad + side;
  final width = t.labelWidth - textX - pad;
  final perLine = room / (lines < 1 ? 1 : lines) * 0.75;
  final font = perLine < 4.2 ? perLine : 4.2;
  final chars = (width / (font * 0.55)).floor();
  return (
    pad: pad,
    side: side,
    textX: textX,
    font: font,
    maxChars: width < 8 || lines == 0 || chars < 4 ? 0 : chars,
  );
}

/// [s] as a PDF string in Latin-1, with `?` for other characters.
String pdfLatin(String s) {
  final latin = String.fromCharCodes(s.runes.map((r) => r < 256 ? r : 63));
  final escaped = latin
      .replaceAll(r'\', r'\\')
      .replaceAll('(', r'\(')
      .replaceAll(')', r'\)');
  return '($escaped)';
}

/// [line] cut to [max] characters with `...` when longer.
String fitLine(String line, int max) =>
    line.length <= max ? line : '${line.substring(0, max - 3)}...';

/// The dark modules of [code] as horizontal runs: column, row and length.
List<(int, int, int)> moduleRuns(QrCode code) {
  final runs = <(int, int, int)>[];
  final n = code.size;
  for (var y = 0; y < n; y++) {
    var x = 0;
    while (x < n) {
      if (code.modules[y * n + x] == 0) {
        x++;
        continue;
      }
      final start = x;
      while (x < n && code.modules[y * n + x] == 1) {
        x++;
      }
      runs.add((start, y, x - start));
    }
  }
  return runs;
}
