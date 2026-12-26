import 'dart:io';
import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:quail/src/reader/code_geometry.dart';
import 'package:quail/src/reader/frame_hints.dart';

FrameView _pgm(Uint8List bytes) {
  final header = String.fromCharCodes(bytes.sublist(0, 20))
      .split(RegExp(r'\s+'));
  final width = int.parse(header[1]);
  final height = int.parse(header[2]);
  return FrameView(
    pixels: Uint8List.sublistView(bytes, bytes.length - width * height),
    width: width,
    height: height,
  );
}

double _mid(Iterable<double> v) => (v.toList()..sort())[v.length ~/ 2];

/// Measures scan-hint accuracy on a corpus exported with
/// `corpus_dump --all <dir>`: `dart run tool/evaluate_hints.dart <dir>`.
void main(List<String> args) {
  final dir = args.single;
  final quality = <String, List<QrFrameQuality>>{};
  final recall = <String, (int, int)>{};
  final hintsBy = <String, Map<String, int>>{};
  final tilt = <String, List<double>>{};
  for (final line in File('$dir/manifest.tsv').readAsLinesSync()) {
    final cols = line.split('\t');
    if (cols[3] != '1') {
      continue;
    }
    final scan = decodeFrame(_pgm(File('$dir/${cols[0]}').readAsBytesSync()));
    final hints = frameHints(scan, const QrHintPolicy()).hints;
    (quality[cols[2]] ??= []).add(scan.quality!);
    final counts = hintsBy[cols[2]] ??= {};
    for (final h in hints) {
      counts[h.name] = (counts[h.name] ?? 0) + 1;
    }
    final code = scan.results.firstOrNull;
    (tilt[cols[2]] ??= []).add(code == null ? 1 : perspectiveRatio(code));
    if (cols[4].isNotEmpty) {
      final (hit, total) = recall[cols[4]] ?? (0, 0);
      final want = ScanHint.values.byName(cols[4]);
      recall[cols[4]] = (hit + (hints.contains(want) ? 1 : 0), total + 1);
    }
  }
  final out = StringBuffer()
    ..writeln(
      '| Degradation | Sharpness | Contrast | Brightness | Glare '
      '| Perspective | Hints |',
    )
    ..writeln('|---|---|---|---|---|---|---|');
  for (final MapEntry(:key, :value) in quality.entries) {
    out.writeln(
      '| $key '
      '| ${_mid(value.map((q) => q.sharpness)).toStringAsFixed(3)} '
      '| ${_mid(value.map((q) => q.contrast)).round()} '
      '| ${_mid(value.map((q) => q.brightness)).round()} '
      '| ${_mid(value.map((q) => q.glare)).toStringAsFixed(3)} '
      '| ${_mid(tilt[key]!).toStringAsFixed(3)} | ${hintsBy[key]} |',
    );
  }
  out
    ..writeln('\n| Labeled hint | Recall |')
    ..writeln('|---|---|');
  for (final MapEntry(:key, :value) in recall.entries) {
    out.writeln('| $key | ${value.$1}/${value.$2} |');
  }
  stdout.write(out);
}
