String _mm(double v) =>
    v.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');

/// [outlines] as an SVG document in millimetres over [bounds], filled dark
/// by the even-odd rule (ADR 0070), in the style of `outlineSvg`.
String warpSvg(
  List<List<(double, double)>> outlines,
  ({double left, double top, double width, double height}) bounds,
) {
  final d = StringBuffer();
  for (final loop in outlines) {
    final points = [
      for (final (x, y) in loop)
        '${_mm(x - bounds.left)} ${_mm(y - bounds.top)}',
    ];
    d.write('M${points.join('L')}Z');
  }
  final (w, h) = (_mm(bounds.width), _mm(bounds.height));
  return [
    '<svg xmlns="http://www.w3.org/2000/svg" width="${w}mm" height="${h}mm" ',
    'viewBox="0 0 $w $h"><path fill="#000000" fill-rule="evenodd" ',
    'd="$d"/></svg>',
  ].join();
}
