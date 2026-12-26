import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:quail/internal.dart';
import 'package:quail/quail.dart';

const _ppm = 6;

/// Measures whether codes read when a logo also hides the alignment
/// patterns under it (ADR 0031): versions 7 to 13 at level H, the largest
/// centred logo the solver accepts, seen straight and tilted. Prints
/// how many quail decoded; with an output folder it also writes the
/// frames as PGM, for other decoders.
void main(List<String> args) {
  final out = args.isEmpty ? null : Directory(args.first)
    ?..createSync(recursive: true);
  final rng = Random(31);
  const tilts = [0.0, 0.35, 0.6, 0.8];
  final read = {
    for (final d in [false, true]) d: List.filled(tilts.length, 0),
  };
  var total = 0;
  for (var version = 7; version <= 13; version++) {
    for (var n = 0; n < 12; n++) {
      final text = List.generate(
        20 + rng.nextInt(20),
        (_) => String.fromCharCode(97 + rng.nextInt(26)),
      ).join();
      final code = QrEncoder(
        options: EncodeOptions(
          ecc: EccLevel.high,
          minVersion: version,
          maxVersion: version,
        ),
      ).encode(text);
      final probe = solveLogo(code, const QrLogo(width: 1, height: 1));
      final side = probe.maxWidth > 0 ? probe.maxWidth : code.size * 0.3;
      final solution = solveLogo(code, QrLogo(width: side, height: side));
      final raster = const QrRenderer()
          .geometry(code, hidden: solution.hidden)
          .rasterize(_ppm);
      total++;
      for (final drop in [false, true]) {
        final gray = Uint8List.fromList(raster.gray);
        _blank(gray, raster.width, code, side, drop: drop);
        for (final (t, tilt) in tilts.indexed) {
          final (frame, w, h) = _tilt(gray, raster.width, tilt, rng);
          final scan = decodeFrame(
            FrameView(pixels: frame, width: w, height: h),
          );
          if (scan.results.any((r) => r.text == text)) {
            read[drop]![t]++;
          }
          if (out != null) {
            File(
              '${out.path}/v${version}_${n}_${drop ? 'drop' : 'keep'}_$t.pgm',
            ).writeAsBytesSync([...'P5\n$w $h\n255\n'.codeUnits, ...frame]);
          }
        }
      }
    }
  }
  stdout
    ..writeln('codes: $total, tilts: $tilts')
    ..writeln('alignment kept:    ${read[false]}')
    ..writeln('alignment dropped: ${read[true]}');
}

void _blank(
  Uint8List g,
  int w,
  QrCode code,
  double side, {
  required bool drop,
}) {
  final roles = moduleRoles(code.version);
  final c = (code.size / 2 + 4) * _ppm;
  final half = side / 2 * _ppm;
  for (var y = 0; y < w; y++) {
    for (var x = 0; x < w; x++) {
      if ((x - c).abs() >= half || (y - c).abs() >= half) {
        continue;
      }
      final mx = x ~/ _ppm - 4;
      final my = y ~/ _ppm - 4;
      final role = roles.roleAt(mx, my);
      final align =
          role == ModuleRole.alignmentBall || role == ModuleRole.alignmentFrame;
      if (!align || drop) {
        g[y * w + x] = ((mx * 7 + my * 13) % 5 == 0) ? 90 : 235;
      }
    }
  }
}

(Uint8List, int, int) _tilt(Uint8List src, int w, double a, Random rng) {
  final size = (w * 1.3).round();
  final out = Uint8List(size * size)..fillRange(0, size * size, 255);
  final s = sin(a);
  final c = cos(a);
  final r = (rng.nextDouble() - 0.5) * 0.4;
  final cr = cos(r);
  final sr = sin(r);
  const f = 1.6;
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final u0 = (x - size / 2) / w;
      final v0 = (y - size / 2) / w;
      final den = c - v0 * s / f;
      final v = v0 / den;
      final u = u0 * (1 / den);
      final ur = u * cr + v * sr;
      final vr = -u * sr + v * cr;
      final sx = ((ur + 0.5) * w).floor();
      final sy = ((vr + 0.5) * w).floor();
      if (sx >= 0 && sy >= 0 && sx < w && sy < w) {
        out[y * size + x] = src[sy * w + sx];
      }
    }
  }
  return (out, size, size);
}
