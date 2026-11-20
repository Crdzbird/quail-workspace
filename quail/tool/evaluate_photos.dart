import 'dart:convert';
import 'dart:io';

import 'package:quail/quail.dart';

import 'src/pgm_frame.dart';

const _primary = QrReadPipeline([
  QrReadOptions(secondChance: false, maxSymbols: 4),
]);
const _second = QrReadPipeline([QrReadOptions(maxSymbols: 4)]);

/// Decode rate of the photographed corpus per condition, with and without
/// the second chance: `dart run tool/evaluate_photos.dart test/photo_corpus`.
void main(List<String> args) {
  final dir = args.single;
  final rows = <String, List<int>>{};
  var wrong = 0;
  final kit = {
    for (final c in jsonDecode(
      File('$dir/kit/codes.json').readAsStringSync(),
    ) as List<Object?>)
      (c! as Map<String, Object?>)['payload'],
  };
  for (final line in File('$dir/manifest.tsv').readAsLinesSync()) {
    final cols = line.split('\t');
    final frame = readPgm('$dir/.cache/${cols[1]}.pgm');
    final counts = rows[cols[3]] ??= [0, 0, 0, 0];
    counts[0]++;
    for (final (i, pipeline) in [_primary, _second].indexed) {
      final watch = Stopwatch()..start();
      final texts = decodeFrame(
        frame,
        pipeline: pipeline,
      ).results.map((r) => r.text);
      counts[3] = watch.elapsedMilliseconds > counts[3]
          ? watch.elapsedMilliseconds
          : counts[3];
      wrong += texts.where((t) => !kit.contains(t) || cols[4].isEmpty).length;
      counts[i + 1] += texts.contains(cols[4]) && cols[4].isNotEmpty ? 1 : 0;
    }
  }
  final out = StringBuffer()
    ..writeln(
      '| Condition | Photos | zxing-cpp only | With second chance | Slowest |',
    )
    ..writeln('|---|---|---|---|---|');
  for (final MapEntry(:key, :value) in rows.entries) {
    out.writeln(
      '| $key | ${value[0]} | ${value[1]} | ${value[2]} | ${value[3]} ms |',
    );
  }
  out.writeln('\nPayloads outside the kit, or codes in negatives: $wrong');
  stdout.write(out);
}
