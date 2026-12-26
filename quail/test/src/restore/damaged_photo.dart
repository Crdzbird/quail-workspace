import 'dart:math';
import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:quail/src/damage/blot.dart';
import 'package:quail/src/damage/finder_zone.dart';
import 'package:quail/src/simulate/blur.dart';
import 'package:quail/src/simulate/gray.dart';
import 'package:quail/src/simulate/light.dart';
import 'package:quail/src/simulate/resample.dart';
import 'package:quail/src/simulate/warp.dart';

const int _ppm = 8;

/// [code] printed at 8 pixels a module with [blots] random dark and light
/// blots of 1.5 modules off its finders, then photographed: blurred,
/// turned 20 degrees, shrunk to 5 pixels a module and given sensor noise.
/// Deterministic for a [seed].
FrameView damagedPhoto(QrCode code, int seed, {int blots = 4}) {
  final random = Random(seed);
  final r = const QrRenderer().geometry(code).rasterize(_ppm);
  final gray = Uint8List.fromList(r.gray);
  final n = code.size;
  for (var b = 0; b < blots;) {
    final cx = random.nextDouble() * n;
    final cy = random.nextDouble() * n;
    if (onFinder(cx, cy, 1.5, n)) {
      continue;
    }
    paintBlot(
      gray,
      r.width,
      (4 + cx) * _ppm,
      (4 + cy) * _ppm,
      1.5 * _ppm,
      b.isEven ? 0 : 255,
    );
    b++;
  }
  final print = padded((px: gray, w: r.width, h: r.height), 4 * _ppm);
  final photo = dim(shrink(tilt(blur(print, 1), 20), 5 / _ppm), 0.9, random);
  return FrameView(pixels: photo.px, width: photo.w, height: photo.h);
}
