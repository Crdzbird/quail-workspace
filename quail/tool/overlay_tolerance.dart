import 'dart:io';
import 'dart:math';

import 'package:quail/quail.dart';
import 'package:quail/src/simulate/blur.dart';
import 'package:quail/src/simulate/resample.dart';

const int _scale = 4;
const int _seeds = 8;

void _noise(QrCode code) {
  for (final share in [1, 2]) {
    final t = [0, 0, 0, 0];
    for (var seed = 0; seed < 100; seed++) {
      final o = overlayCode(code, random: Random(seed));
      final masks = share == 1 ? o.first : o.second;
      for (var i = 0; i < masks.length; i++) {
        final (x, y) = (i % o.cells - 4, i ~/ o.cells - 4);
        final inside = x >= 0 && y >= 0 && x < code.size && y < code.size;
        t[(inside && code.isDark(x, y) ? 2 : 0) + (masks[i] == 9 ? 1 : 0)]++;
      }
    }
    final n = t.reduce((a, b) => a + b);
    var chi = 0.0;
    for (var i = 0; i < 4; i++) {
      final e = (t[i & 2] + t[(i & 2) + 1]) * (t[i & 1] + t[2 + (i & 1)]) / n;
      chi += (t[i] - e) * (t[i] - e) / e;
    }
    stdout.writeln(
      'share $share: ${t[1] + t[3]} of $n modules pattern 9, '
      'chi-square against darkness ${chi.toStringAsFixed(3)}',
    );
  }
}

String _reads(
  QrCode code,
  String text,
  double dx,
  double dy,
  int radius, {
  double scale = 1,
}) {
  var (plainReads, smoothReads) = (0, 0);
  for (var seed = 0; seed < _seeds; seed++) {
    final o = overlayCode(code, random: Random(seed));
    final s = o.stack(scale: _scale, dx: dx * _scale, dy: dy * _scale);
    final g = shrink(blur((px: s.gray, w: s.width, h: s.width), radius), scale);
    final plain = decodeFrame(
      FrameView(pixels: g.px, width: g.w, height: g.h),
      pipeline: QrReadPipeline.stillImage,
    ).results.firstOrNull?.text;
    final smoothed = readOverlay(
      FrameView(pixels: g.px, width: g.w, height: g.h),
    );
    plainReads += plain == text ? 1 : 0;
    smoothReads += smoothed == text ? 1 : 0;
  }
  return '$plainReads/$smoothReads';
}

/// How far overlay shares may slip and still read (ADR 0085): `dart run
/// tool/overlay_tolerance.dart`. Shares at 4 pixels a subpixel, stacked
/// with the second moved across, down or diagonally by a share of a
/// subpixel, blurred by a radius of pixels, read with the still image
/// pipeline as they are, then with `readOverlay`; each cell counts reads
/// out of 8 random splits, plain then smoothed. Last, the
/// stacks unblurred but shrunk by area to fewer pixels a module. First,
/// over 100 splits, how often each share uses pattern 9 and the
/// chi-square of pattern against module darkness (1 degree of freedom).
void main() {
  const text = 'https://example.com/overlay/0052';
  final code = const QrEncoder().encode(text);
  stdout.writeln('version ${code.version}, $_scale pixels a subpixel');
  _noise(code);
  const shifts = <double>[0, 0.1, 0.2, 0.25, 0.3, 0.4, 0.5, 0.75, 1];
  stdout.writeln('shift in subpixels: ${shifts.join(' ')}');
  for (final (name, ax, ay) in [
    ('across', 1.0, 0.0),
    ('down', 0.0, 1.0),
    ('diagonal', 1.0, 1.0),
  ]) {
    for (final radius in [0, 1, 2, 3, 4]) {
      final row = [
        for (final s in shifts) _reads(code, text, s * ax, s * ay, radius),
      ];
      stdout.writeln('$name, blur $radius px: ${row.join(' ')}');
    }
  }
  for (final perModule in [6, 4, 3, 2]) {
    final row = [
      for (final s in shifts)
        _reads(code, text, s, 0, 0, scale: perModule / (2 * _scale)),
    ];
    stdout.writeln('across, $perModule px a module: ${row.join(' ')}');
  }
}
