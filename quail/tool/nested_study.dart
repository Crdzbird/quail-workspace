import 'dart:io';
import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:quail/src/simulate/gray.dart';
import 'package:quail/src/simulate/resample.dart';

const String _far = 'https://example.com/far';
const String _near = 'https://example.com/near';

String _reads(Gray g) {
  final texts = decodeFrame(
    FrameView(pixels: g.px, width: g.w, height: g.h),
    pipeline: QrReadPipeline.stillImage,
  ).results.map((r) => r.text).toSet();
  return [
    if (texts.contains(_far)) 'outer',
    if (texts.contains(_near)) 'inner',
  ].join('+');
}

Gray _crop(Gray g, int left, int side) {
  final px = Uint8List(side * side);
  for (var y = 0; y < side; y++) {
    px.setRange(y * side, y * side + side, g.px, (left + y) * g.w + left);
  }
  return (px: px, w: side, h: side);
}

/// Measures nested codes (ADR 0071): the cleared square the logo solver
/// allows at each outer version, then for versions 3 to 6 which codes read
/// in the whole image shrunk to fewer pixels per outer module, and in a
/// crop of the square shrunk to fewer pixels per inner module.
void main() {
  for (var v = 3; v <= 40; v++) {
    final code = QrEncoder(
      options: EncodeOptions(ecc: EccLevel.high, minVersion: v),
    ).encode(_far);
    final s = solveLogo(
      code,
      const QrLogo(width: 1, height: 1, padding: 0, keepAlignment: false),
    );
    final w = (s.maxWidth + 1e-6).floor();
    final box = w.isOdd ? w : w - 1;
    final share = (box / code.size * 100).toStringAsFixed(1);
    stdout.writeln(
      box < 1
          ? 'version ${code.version}: no square'
          : 'version ${code.version}: square $box, $share%',
    );
  }
  const ppm = 16;
  for (final v in [3, 4, 5, 6]) {
    final n = nestCodes(_far, _near, outerVersion: v);
    final r = n.rasterize(ppm);
    final g = (px: r.gray, w: r.width, h: r.height);
    final pitch = n.innerPitch.toStringAsFixed(2);
    stdout.writeln(
      'outer ${n.outer.version}, inner ${n.inner.version}, square ${n.box}, '
      'inner module $pitch outer modules',
    );
    for (final p in <double>[16, 8, 6, 4, 3, 2.5, 2, 1.5, 1.2]) {
      stdout.writeln(
        '  whole, $p px/outer module: ${_reads(shrink(g, p / ppm))}',
      );
    }
    final left = (4 + n.boxStart - 1) * ppm;
    final crop = _crop(g, left, (n.box + 2) * ppm);
    for (final p in <double>[8, 4, 3, 2.5, 2, 1.5]) {
      final scale = p / (n.innerPitch * ppm);
      stdout.writeln(
        '  square, $p px/inner module: ${_reads(shrink(crop, scale))}',
      );
    }
  }
}
