import 'dart:io';
import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:quail/src/reader/bench_frames.dart';

/// Times the reader on a 1280 x 720 gray8 frame (section 8):
/// `dart run tool/bench_reader.dart`.
void main() {
  final frames = {
    'one code (version 3, 6 px/module)': benchFrame(
      'https://example.com/bench',
    ),
    'no code': FrameView(
      pixels: Uint8List(1280 * 720)..fillRange(0, 1280 * 720, 200),
      width: 1280,
      height: 720,
    ),
  };
  const pipelines = {
    'fast': QrReadPipeline.fast,
    'balanced': QrReadPipeline.balanced,
    'thorough': QrReadPipeline.thorough,
  };
  for (final MapEntry(key: label, value: frame) in frames.entries) {
    stdout.writeln(label);
    for (final MapEntry(key: name, value: pipeline) in pipelines.entries) {
      final r = benchDecode(frame, pipeline);
      stdout.writeln(
        '  $name: p50 ${r.p50} us, p95 ${r.p95} us, decoded ${r.decoded}',
      );
    }
  }
}
