import 'package:quail/src/maker/braille_size.dart';

/// Where the parts of a tactile code go, in millimetres with y up (ADR
/// 0067): the label grid's columns (`labelKinds`: -2 flat, -1 the
/// orientation mark, `2 * cell + column` a braille dot column) and rows
/// (a margin, then three dot rows), the strip up to `seamTop`, and the
/// code's columns and rows; `codeOffset` is 1 when the code has a flat
/// column on each side because the label is wider.
typedef TactileLayout = ({
  double width,
  List<double> labelXs,
  List<int> labelKinds,
  List<double> labelYs,
  double seamTop,
  List<double> codeXs,
  int codeOffset,
  List<double> codeYs,
});

/// The layout of a label of [cells] braille cells under a code of [side]
/// modules, quiet zone included, at [moduleMm].
TactileLayout tactileLayout(
  int cells,
  int side,
  double moduleMm,
  int quietZone,
) {
  const p = BrailleSize.dotSpacing;
  const inset = p / 2 - BrailleSize.dotRadius;
  const gap = BrailleSize.clearance - inset;
  const between = BrailleSize.cellSpacing - 2 * p;
  final labelWidth = p + gap + cells * 2 * p + (cells - 1) * between;
  final codeWidth = side * moduleMm;
  final wide = labelWidth + 2 * BrailleSize.margin;
  final width = wide > codeWidth ? wide : codeWidth;
  final parts = <(double, int)>[
    ((width - labelWidth) / 2, -2),
    (p, -1),
    (gap, -2),
    for (var c = 0; c < cells; c++) ...[
      if (c > 0) (between, -2),
      (p, 2 * c),
      (p, 2 * c + 1),
    ],
    (0, -2),
  ];
  var x = 0.0;
  final labelXs = [0.0];
  for (final (w, _) in parts.take(parts.length - 1)) {
    x += w;
    labelXs.add(x);
  }
  labelXs.add(width);
  const m = BrailleSize.margin;
  final labelYs = [0.0, m, m + p, m + 2 * p, m + 3 * p];
  final rise = BrailleSize.clearance - quietZone * moduleMm - inset;
  final seamTop = labelYs.last + (rise > 1 ? rise : 1);
  final e = (width - codeWidth) / 2;
  return (
    width: width,
    labelXs: labelXs,
    labelKinds: [for (final (_, kind) in parts) kind],
    labelYs: labelYs,
    seamTop: seamTop,
    codeXs: [
      if (e > 0) 0.0,
      for (var k = 0; k < side; k++) e + k * moduleMm,
      if (e > 0) e + side * moduleMm,
      width,
    ],
    codeOffset: e > 0 ? 1 : 0,
    codeYs: [for (var k = 0; k <= side; k++) seamTop + k * moduleMm],
  );
}
