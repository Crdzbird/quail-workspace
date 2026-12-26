import 'dart:convert';
import 'dart:io';

import 'package:quail/quail.dart';
import 'package:quail/src/simulate/blur.dart';
import 'package:quail/src/simulate/gray.dart';
import 'package:quail/src/simulate/resample.dart';
import 'package:quail/src/simulate/warp.dart';

FrameView _view(Gray g) => FrameView(pixels: g.px, width: g.w, height: g.h);

String _ecc(QrReadResult? r) =>
    r == null ? 'no read' : (r.info.unusedEcc ?? 0).toStringAsFixed(2);

QrReadResult? _read(Gray g) => decodeFrame(
  _view(g),
  pipeline: QrReadPipeline.stillImage,
).results.firstOrNull;

/// Watermark capacity per version, its survival under blur, shrinking
/// and tilt beside the code's own unused error correction with and
/// without it, and false finds on plain codes: `dart run tool/watermark_survival.dart`
/// (ADR 0078).
void main() {
  for (final v in [3, 4, 5, 6, 8, 10, 15, 20]) {
    final code = QrEncoder(
      options: EncodeOptions(minVersion: v, maxVersion: v),
    ).encode('https://example.com/watermark/0045');
    stdout.writeln('version $v: ${watermarkCapacity(code)} bytes');
  }
  const text = 'https://example.com/watermark/0045';
  final code = const QrEncoder(
    options: EncodeOptions(minVersion: 5, maxVersion: 5),
  ).encode(text);
  final message = utf8.encode('quail');
  final plainRaster = const QrRenderer().geometry(code).rasterize(10);
  final plain = (
    px: plainRaster.gray,
    w: plainRaster.width,
    h: plainRaster.height,
  );
  for (final notch in [0.15, 0.2, 0.25, 0.3]) {
    final r = watermarkCode(code, message, notch: notch).rasterize(10);
    final marked = (px: r.gray, w: r.width, h: r.width);
    for (final radius in [0, 1, 2, 3, 4, 5]) {
      final g = blur(marked, radius);
      final mark = readWatermark(_view(g), notch: notch);
      stdout.writeln(
        'notch $notch blur ${radius * 2 / 10}: watermark '
        '${mark != null && utf8.decode(mark) == 'quail'}, unused ecc '
        '${_ecc(_read(g))} against plain ${_ecc(_read(blur(plain, radius)))}',
      );
    }
    for (final ppm in [8, 6, 5, 4, 3, 2]) {
      final g = shrink(marked, ppm / 10);
      final mark = readWatermark(_view(g), notch: notch);
      stdout.writeln(
        'notch $notch $ppm px per module: watermark '
        '${mark != null && utf8.decode(mark) == 'quail'}, unused ecc '
        '${_ecc(_read(g))} against plain '
        '${_ecc(_read(shrink(plain, ppm / 10)))}',
      );
    }
  }
  final tilted = watermarkCode(code, message).rasterize(10);
  for (final degrees in [15, 30, 45]) {
    final g = tilt(
      padded((px: tilted.gray, w: tilted.width, h: tilted.width), 60),
      degrees.toDouble(),
    );
    stdout.writeln(
      'notch 0.2 tilt $degrees: watermark '
      '${utf8.decode(readWatermark(_view(g)) ?? []) == 'quail'}',
    );
  }
  var found = 0;
  for (var i = 0; i < 300; i++) {
    final c = const QrEncoder().encode('https://example.com/plain/$i');
    final r = const QrRenderer().geometry(c).rasterize(6);
    found +=
        readWatermark(
              FrameView(pixels: r.gray, width: r.width, height: r.height),
            ) ==
            null
        ? 0
        : 1;
  }
  stdout.writeln('watermarks found in 300 plain codes: $found');
}
