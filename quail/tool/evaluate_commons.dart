import 'dart:io';

import 'package:quail/quail.dart';

import 'src/commons_labels.dart';
import 'src/pgm_frame.dart';

const _noSecond = QrReadPipeline([
  QrReadOptions(maxSymbols: 16, secondChance: false),
  QrReadOptions(
    maxSymbols: 16,
    secondChance: false,
    binarizer: QrBinarizer.globalHistogram,
  ),
  QrReadOptions(
    maxSymbols: 16,
    secondChance: false,
    binarizer: QrBinarizer.fixedThreshold,
  ),
], budget: Duration(seconds: 10));

const Map<String, QrReadPipeline> _pipelines = {
  'fast': QrReadPipeline.fast,
  'balanced': QrReadPipeline.balanced,
  'styled': QrReadPipeline.styled,
  'stillImage without second chance': _noSecond,
  'stillImage': QrReadPipeline.stillImage,
};

/// Decode rate of quail on the Commons photographs against the reference
/// labels: `dart run tool/evaluate_commons.dart test/photo_corpus`.
void main(List<String> args) {
  final dir = args.single;
  final (ids, labels, extras) = loadCommons(dir);
  final codes = labels.values.fold(0, (sum, s) => sum + s.length);
  stdout
    ..writeln(
      'Photos ${ids.length}, with a labeled code ${labels.length}, '
      'labeled codes $codes',
    )
    ..writeln('| Pipeline | Photos | Codes | Extra | Unexplained | p50 | p95 |')
    ..writeln('|---|---|---|---|---|---|---|');
  for (final MapEntry(:key, :value) in _pipelines.entries) {
    _run(key, value, dir, ids, labels, extras);
  }
}

void _run(
  String name,
  QrReadPipeline pipeline,
  String dir,
  List<String> ids,
  Map<String, Set<String>> labels,
  Set<String> extras,
) {
  final times = <int>[];
  var photos = 0;
  var codes = 0;
  var extra = 0;
  final unlabeled = <String>[];
  for (final id in ids) {
    final frame = readPgm('$dir/.cache/commons/$id.pgm');
    final watch = Stopwatch()..start();
    final scan = decodeFrame(frame, pipeline: pipeline, charsetFallback: true);
    times.add(watch.elapsedMicroseconds);
    final texts = {for (final r in scan.results) payloadHash(r)};
    final expected = labels[id] ?? const <String>{};
    final hits = texts.intersection(expected).length;
    photos += hits > 0 ? 1 : 0;
    codes += hits;
    extra += texts.where((t) => extras.contains('$id $t')).length;
    unlabeled.addAll(
      texts
          .difference(expected)
          .map((t) => '$id $t')
          .where((key) => !extras.contains(key))
          .map((key) => key.substring(0, 17)),
    );
  }
  times.sort();
  String ms(double q) =>
      (times[((times.length - 1) * q).round()] / 1000).toStringAsFixed(1);
  stdout.writeln(
    '| $name | $photos | $codes | $extra | ${unlabeled.length} '
    '| ${ms(0.5)} ms | ${ms(0.95)} ms |',
  );
  for (final u in unlabeled) {
    stderr.writeln('$name unlabeled: $u');
  }
}
