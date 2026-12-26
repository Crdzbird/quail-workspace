import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/gray_image.dart';
import 'package:quail_trust/quail_trust.dart';

final List<int> _secret = List.generate(32, (i) => 255 - i);

Uint8List _smear(Uint8List px, int w, {required bool rows}) {
  final out = Uint8List(px.length);
  for (var i = 0; i < px.length; i++) {
    final (x, y) = (i % w, i ~/ w);
    var sum = 0;
    for (var d = -2; d <= 2; d++) {
      final (sx, sy) = rows
          ? ((x + d).clamp(0, w - 1), y)
          : (x, (y + d).clamp(0, w - 1));
      sum += px[sy * w + sx];
    }
    out[i] = sum ~/ 5;
  }
  return out;
}

Uint8List _copy(Uint8List px, int w) {
  final soft = _smear(_smear(px, w, rows: true), w, rows: false);
  for (var i = 0; i < soft.length; i++) {
    soft[i] = soft[i] < 128 ? 0 : 255;
  }
  return soft;
}

Uint8List _patch(Uint8List px, int w, int left, int side) {
  final out = Uint8List(side * side);
  for (var y = 0; y < side; y++) {
    out.setRange(y * side, (y + 1) * side, px, (left + y) * w + left);
  }
  return out;
}

String _check(Uint8List px, int w) {
  final c = checkCopy(FrameView(pixels: px, width: w, height: w), _secret);
  return '${c.verdict.name}, score ${c.score.toStringAsFixed(3)}';
}

/// A code with a copy detection patch, and its patch as printed and after
/// a simulated photocopy (two rounds of blur and threshold), each checked.
Future<List<(String, ui.Image)>> copyViews() async {
  final code = copyProtect('https://pub.dev/packages/quail_trust', _secret);
  final r = code.rasterize(4);
  final w = r.width;
  final copy = _copy(_copy(r.gray, w), w);
  final left = (4 + code.boxStart) * 16;
  final side = code.box * 16;
  return [
    ('the code', await grayImage(r.gray, w, w)),
    (
      'patch, print: ${_check(r.gray, w)}',
      await grayImage(_patch(r.gray, w, left, side), side, side),
    ),
    (
      'patch, copy: ${_check(copy, w)}',
      await grayImage(_patch(copy, w, left, side), side, side),
    ),
  ];
}
