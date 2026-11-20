import 'dart:io';
import 'dart:typed_data';

import 'package:qr_code_vision/qr_code_vision.dart' as vision;
import 'package:quail/quail.dart';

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

/// Reads the generated corpus exported by `corpus_dump --all DIR` with
/// qr_code_vision and with quail's `balanced`, `styled` and `stillImage`
/// pipelines, per condition:
/// `dart run bin/styled.dart DIR`.
void main(List<String> args) {
  final dir = args.single;
  final rows = <String, List<int>>{};
  var wrong = 0;
  var crashes = 0;
  for (final line in File('$dir/manifest.tsv').readAsLinesSync()) {
    final cols = line.split('\t');
    final frame = readPgm('$dir/${cols[0]}');
    final counts = rows[cols[2]] ??= [0, 0, 0, 0, 0];
    final expected = cols[3] == '1'
        ? _payloads[int.parse(cols[1].split('/p').last)]
        : null;
    final vision = _vision(frame);
    final quail = decodeFrame(frame).results.map((r) => r.text).toSet();
    final styled = decodeFrame(
      frame,
      pipeline: QrReadPipeline.styled,
    ).results.map((r) => r.text).toSet();
    final still = decodeFrame(
      frame,
      pipeline: QrReadPipeline.stillImage,
    ).results.map((r) => r.text).toSet();
    crashes += vision == '<crash>' ? 1 : 0;
    wrong += vision != null && vision != expected && vision != '<crash>'
        ? 1
        : 0;
    wrong += quail.where((t) => t != expected).length;
    wrong += still.where((t) => t != expected).length;
    wrong += styled.where((t) => t != expected).length;
    counts[0] += expected == null ? 0 : 1;
    counts[1] += vision == expected && expected != null ? 1 : 0;
    counts[2] += quail.contains(expected) ? 1 : 0;
    counts[3] += styled.contains(expected) ? 1 : 0;
    counts[4] += still.contains(expected) ? 1 : 0;
  }
  stdout
    ..writeln(
      '| Condition | Codes | qr_code_vision | balanced | styled | stillImage |',
    )
    ..writeln('|---|---|---|---|---|---|');
  for (final MapEntry(:key, :value) in rows.entries) {
    stdout.writeln('| $key | ${value.join(' | ')} |');
  }
  final total = [
    for (var i = 0; i < 5; i++) rows.values.fold(0, (sum, v) => sum + v[i]),
  ];
  stdout.writeln(
    '| all | ${total.join(' | ')} |\n\n'
    'Wrong payloads or codes in negatives: $wrong; crashes: $crashes',
  );
}
