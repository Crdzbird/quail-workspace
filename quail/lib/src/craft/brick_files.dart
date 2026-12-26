import 'package:quail/src/craft/qr_brick_plan.dart';

String _mm(num v) => v.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');

/// [plan] seen from above as an SVG document in millimetres (ADR 0080):
/// each plate a rounded rectangle with its studs as circles 4.8 mm
/// across, [dark] and [light] plates outlined in grey, on a grey
/// baseplate.
String brickSvg(
  QrBrickPlan plan, {
  String dark = '#1b1b1b',
  String light = '#f2f2f2',
}) {
  const p = QrBrickPlan.studMm;
  final s = _mm(plan.sideMm);
  final out = StringBuffer(
    '<svg xmlns="http://www.w3.org/2000/svg" width="${s}mm" height="${s}mm" '
    'viewBox="0 0 $s $s"><rect width="$s" height="$s" fill="#9a9a9a"/> '
    '<g stroke="#808080" stroke-width="0.2">',
  );
  for (final part in plan.parts) {
    final fill = part.dark ? dark : light;
    out.write(
      '<rect x="${_mm(part.x * p + 0.1)}" y="${_mm(part.y * p + 0.1)}" '
      'width="${_mm(part.width * p - 0.2)}" '
      'height="${_mm(part.height * p - 0.2)}" rx="0.5" fill="$fill"/>',
    );
    for (var j = part.y; j < part.y + part.height; j++) {
      for (var i = part.x; i < part.x + part.width; i++) {
        out.write(
          '<circle cx="${_mm((i + 0.5) * p)}" cy="${_mm((j + 0.5) * p)}" '
          'r="2.4" fill="$fill"/>',
        );
      }
    }
  }
  return (out..write('</g></svg>')).toString();
}

/// The parts list of [plan] as CSV (ADR 0080): a header, then one line per
/// colour and plate size with the count, and a last line for the
/// baseplate.
String brickCsv(QrBrickPlan plan) => [
  'colour,size,count',
  for (final p in plan.partsList)
    '${p.dark ? 'black' : 'white'},${p.size},${p.count}',
  'baseplate,${plan.side}x${plan.side},1',
].join('\n');
