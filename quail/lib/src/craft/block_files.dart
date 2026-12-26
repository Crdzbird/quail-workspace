import 'dart:convert';

import 'package:quail/src/craft/craft_cells.dart';
import 'package:quail/src/reference/qr_code.dart';

List<String> _rows(QrCode code, int quietZone, String dark, String light) {
  final cells = craftCells(code, quietZone);
  final side = code.size + 2 * quietZone;
  return [
    for (var y = 0; y < side; y++)
      cells
          .sublist(y * side, y * side + side)
          .map((c) => c ? dark : light)
          .join(','),
  ];
}

/// [code] as a grid of blocks for a block game, as CSV (ADR 0080): one
/// line per row from the top, one block name per cell, [dark] or
/// [light], with a border of [quietZone] light blocks.
String blockCsv(
  QrCode code, {
  int quietZone = 2,
  String dark = 'black',
  String light = 'white',
}) => _rows(code, quietZone, dark, light).join('\n');

/// [code] as a grid of blocks for a block game, as JSON (ADR 0080):
/// `width` and `height` in blocks, a `palette` of [light] then [dark], and
/// `rows` from the top, each a string of palette indices, one per block,
/// with a border of [quietZone] light blocks.
String blockJson(
  QrCode code, {
  int quietZone = 2,
  String dark = 'black',
  String light = 'white',
}) {
  final side = code.size + 2 * quietZone;
  return jsonEncode({
    'width': side,
    'height': side,
    'palette': [light, dark],
    'rows': [
      for (final r in _rows(code, quietZone, '1', '0')) r.replaceAll(',', ''),
    ],
  });
}
