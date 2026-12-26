import 'dart:io';
import 'dart:math';

import 'package:quail/quail.dart';

String _read(String text, QrWarp warp, double mm, bool pre, QrWarp from) {
  final h = mm / 2;
  final corners = [(-h, -h), (h, -h), (h, h), (-h, h)];
  if (pre && corners.any((c) => warp.toPrint(c.$1, c.$2) == null)) {
    return 'no fit';
  }
  final code = QrEncoder(options: EncodeOptions(minVersion: _version))
      .encode(text);
  final printed = warpCode(code, warp, widthMm: mm, prewarp: pre);
  final f = printed.cameraView(from: from, pixels: _pixels);
  return decodeFrame(f).results.firstOrNull?.text == text ? 'reads' : '-';
}

int _pixels = 360;
int _version = 1;

void _row(String label, QrWarp warp, double mm, [QrWarp? from]) {
  const t = 'https://example.com/bottle';
  final plain = _read(t, warp, mm, false, from ?? warp);
  final pre = _read(t, warp, mm, true, from ?? warp);
  stdout.writeln('$label: plain $plain, pre-warped $pre');
}

/// Measures how far plain and pre-warped codes read on cylinders and at
/// angles (ADR 0070), through the simulated camera of `cameraView`, and how
/// far a pre-warped print tolerates a viewer away from its design point.
/// Arguments: camera pixels (360) and the smallest version (1).
void main(List<String> args) {
  _pixels = args.isEmpty ? 360 : int.parse(args[0]);
  _version = args.length < 2 ? 1 : int.parse(args[1]);
  stdout.writeln('version from $_version, camera $_pixels px');
  for (final d in <double>[200, 100, 60, 50, 40, 35, 30, 25]) {
    final w = QrCylinderWarp(diameterMm: d, distanceMm: 250);
    _row('cylinder ${d}mm, code 30mm at 250mm', w, 30);
  }
  for (final mm in <double>[40, 45, 50, 55]) {
    _row('cylinder 60mm, code ${mm}mm', _bottle, mm);
  }
  for (final t in <double>[5, 10, 15, 20, 25, 30, 40]) {
    final f = QrCylinderWarp(diameterMm: 60, distanceMm: 250, turnDegrees: t);
    _row('cylinder 60mm, code 30mm, turned $t deg', _bottle, 30, f);
  }
  for (final s in <double>[80, 100, 150, 400, 1000]) {
    final f = QrCylinderWarp(diameterMm: 60, distanceMm: s);
    _row('cylinder 60mm, code 30mm, seen from ${s}mm', _bottle, 30, f);
  }
  for (final e in <double>[60, 45, 30, 20, 15, 10, 7, 5, 3]) {
    final w = QrAngledWarp(
      heightMm: 1600,
      distanceMm: 1600 / tan(e * pi / 180),
    );
    final long = (warpCode(_plain, w, widthMm: 300).bounds.height / 10).round();
    _row('floor at $e deg, print ${long}cm long', w, 300);
  }
  const floor = QrAngledWarp(heightMm: 1600, distanceMm: 6000);
  for (final (h, d) in <(double, double)>[
    (1600, 3000),
    (1600, 4500),
    (1600, 8000),
    (1600, 12000),
    (1000, 6000),
    (2200, 6000),
  ]) {
    final f = QrAngledWarp(heightMm: h, distanceMm: d);
    _row('floor for 1600/6000 seen from $h/$d', floor, 300, f);
  }
}

final QrCode _plain = const QrEncoder().encode('https://example.com/bottle');

const QrCylinderWarp _bottle = QrCylinderWarp(diameterMm: 60, distanceMm: 250);
