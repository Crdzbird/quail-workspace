import 'dart:io';
import 'dart:typed_data';

import 'package:quail/quail.dart';

import 'src/commons_labels.dart';
import 'src/pgm_frame.dart';

const QrReadOptions _quick = QrReadOptions(
  tryHarder: false,
  tryRotate: false,
  tryInvert: false,
  secondChance: false,
);

const Map<String, QrReadPipeline> _pipelines = {
  'fast': QrReadPipeline.fast,
  'balanced before 2026-11-20 (escalate on detection)': QrReadPipeline(
    [_quick, QrReadOptions()],
    escalateOnDetection: true,
    measureQuality: true,
  ),
  'balanced': QrReadPipeline.balanced,
  'styled': QrReadPipeline.styled,
};

FrameView _camera(FrameView photo) {
  final step = (photo.width / 1280).ceil();
  final width = photo.width ~/ step;
  final height = photo.height ~/ step;
  final out = Uint8List(width * height);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      out[y * width + x] = photo.pixels[y * step * photo.width + x * step];
    }
  }
  return FrameView(pixels: out, width: width, height: height);
}

/// Cost of each camera pipeline on real frames without a readable code:
/// the Commons photos no reference decoder reads, scaled down to at most
/// 1280 pixels wide like a camera stream frame. Five runs per photo:
/// `dart run tool/bench_no_code.dart test/photo_corpus`.
void main(List<String> args) {
  final dir = args.single;
  final (ids, labels, _) = loadCommons(dir);
  final frames = [
    for (final id in ids)
      if (!labels.containsKey(id))
        _camera(readPgm('$dir/.cache/commons/$id.pgm')),
  ];
  stdout
    ..writeln('${frames.length} frames without a labeled code')
    ..writeln('| Pipeline | Codes read | p50 | p95 | max |')
    ..writeln('|---|---|---|---|---|');
  for (final MapEntry(:key, :value) in _pipelines.entries) {
    final times = <int>[];
    var read = 0;
    for (final frame in frames) {
      for (var run = 0; run < 5; run++) {
        final scan = decodeFrame(frame, pipeline: value);
        times.add(scan.elapsed.inMicroseconds);
        read += run == 0 ? scan.results.length : 0;
      }
    }
    times.sort();
    String ms(double q) =>
        (times[((times.length - 1) * q).round()] / 1000).toStringAsFixed(1);
    stdout.writeln(
      '| $key | $read | ${ms(0.5)} ms | ${ms(0.95)} ms | ${ms(1)} ms |',
    );
  }
}
