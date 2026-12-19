import 'dart:io';
import 'dart:typed_data';

import 'package:qr_code_vision/qr_code_vision.dart' as vision;
import 'package:quail/quail.dart';
import 'package:zxing2/qrcode.dart' as zxing;

import '../../../quail/tool/src/pgm_frame.dart';

const String _medium =
    'Quail reader corpus: medium payload with Unicode '
    '\u00E9\u6F22\u5B57 and punctuation, 1234567890.';

final List<String> _payloads = [
  'https://example.com/quail/m7?id=42',
  _medium,
  'LONG PAYLOAD FOR VERSION SPREAD 0123456789 abcdef ${'q' * 380}',
];

String? _vision(FrameView frame) {
  final rgba = Uint8List(frame.width * frame.height * 4);
  for (var i = 0; i < frame.width * frame.height; i++) {
    rgba
      ..[i * 4] = frame.pixels[i]
      ..[i * 4 + 1] = frame.pixels[i]
      ..[i * 4 + 2] = frame.pixels[i]
      ..[i * 4 + 3] = 255;
  }
  final code = vision.QrCode();
  try {
    code.scanRgbaBytes(rgba, frame.width, frame.height);
  } on Object {
    return '<crash>';
  }
  return code.content?.text;
}

String? _zxing2(FrameView frame) {
  final argb = Int32List(frame.width * frame.height);
  for (var i = 0; i < argb.length; i++) {
    argb[i] = 0xFF000000 | frame.pixels[i] * 0x010101;
  }
  final source = zxing.RGBLuminanceSource(frame.width, frame.height, argb);
  try {
    return zxing.QRCodeReader()
        .decode(zxing.BinaryBitmap(zxing.HybridBinarizer(source)))
        .text;
  } on zxing.ReaderException {
    return null;
  } on Object {
    return '<crash>';
  }
}

String? _quail(FrameView frame, QrReadPipeline pipeline) => decodeFrame(
  frame,
  pipeline: pipeline,
).results.where((r) => r.isValid).firstOrNull?.text;

final Map<String, String? Function(FrameView)> _readers = {
  'quail balanced': (f) => _quail(f, QrReadPipeline.balanced),
  'quail styled': (f) => _quail(f, QrReadPipeline.styled),
  'quail stillImage': (f) => _quail(f, QrReadPipeline.stillImage),
  'zxing2 0.2.4': _zxing2,
  'qr_code_vision 0.1.2': _vision,
};

/// Reads the generated corpus exported by `corpus_dump --all DIR` with three
/// pipelines of quail, zxing2 and qr_code_vision, and prints the codes each
/// read with the right text, its wrong texts, crashes and median time:
/// `dart run bin/styled.dart DIR`.
void main(List<String> args) {
  final dir = args.single;
  final frames = <(FrameView, String?)>[];
  for (final line in File('$dir/manifest.tsv').readAsLinesSync()) {
    final cols = line.split('\t');
    frames.add((
      readPgm('$dir/${cols[0]}'),
      cols[3] == '1' ? _payloads[int.parse(cols[1].split('/p').last)] : null,
    ));
  }
  final codes = frames.where((f) => f.$2 != null).length;
  stdout
    ..writeln('| Reader | Read of $codes | Wrong | Crashes | Median |')
    ..writeln('|---|---|---|---|---|');
  for (final MapEntry(key: name, value: read) in _readers.entries) {
    read(frames.first.$1);
    var right = 0;
    var wrong = 0;
    var crashes = 0;
    final times = <int>[];
    for (final (frame, expected) in frames) {
      final watch = Stopwatch()..start();
      final text = read(frame);
      times.add(watch.elapsedMicroseconds);
      crashes += text == '<crash>' ? 1 : 0;
      right += text != null && text == expected ? 1 : 0;
      wrong += text != null && text != expected && text != '<crash>' ? 1 : 0;
    }
    times.sort();
    final median = times[times.length ~/ 2];
    stdout.writeln('| $name | $right | $wrong | $crashes | $median us |');
  }
}
