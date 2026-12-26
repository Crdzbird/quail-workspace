import 'package:quail/src/craft/qr_stitch_chart.dart';

/// [chart] as a printable SVG chart, one unit per cell (ADR 0080): a grid
/// with every tenth line bold, the symbol X drawn in each cell to
/// stitch, and a key under the grid with the thread, the stitch count
/// and the finished size.
String stitchSvg(QrStitchChart chart) {
  final s = chart.side;
  final grid = StringBuffer();
  final bold = StringBuffer();
  for (var k = 0; k <= s; k++) {
    (k % 10 == 0 ? bold : grid).write('M$k 0V${s}M0 ${k}H$s');
  }
  final marks = StringBuffer();
  for (var y = 0; y < s; y++) {
    for (var x = 0; x < s; x++) {
      if (chart.stitched(x, y)) {
        marks.write(
          'M${x + 0.2} ${y + 0.2}l0.6 0.6M${x + 0.8} ${y + 0.2}l-0.6 0.6',
        );
      }
    }
  }
  final cm = (chart.sideMm / 10).toStringAsFixed(1);
  final metres = chart.threadMetres.toStringAsFixed(1);
  final floss = '${chart.strands} strands, ${chart.skeins} skein(s)';
  final key = [
    '${QrStitchChart.symbol} black: ${chart.stitches} full stitches',
    '${chart.fabricCount}-count fabric, $cm by $cm cm',
    '$metres m of floss, $floss',
  ];
  final h = s + 1 + 1.5 * key.length;
  const font = 'font-size="1" font-family="sans-serif"';
  return [
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="-0.5 -0.5 ${s + 1} $h">',
    '<rect x="-0.5" y="-0.5" width="${s + 1}" height="$h" fill="#ffffff"/>',
    '<path fill="none" stroke="#b0b0b0" stroke-width="0.04" d="$grid"/>',
    '<path fill="none" stroke="#404040" stroke-width="0.1" d="$bold"/>',
    '<path fill="none" stroke="#000000" stroke-width="0.12" d="$marks"/>',
    for (var i = 0; i < key.length; i++)
      '<text x="0" y="${s + 1.5 + 1.5 * i}" $font>${key[i]}</text>',
    '</svg>',
  ].join();
}
