import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:qr_code_vision/qr_code_vision.dart';

import '../../../quail/tool/src/commons_labels.dart';
import '../../../quail/tool/src/pgm_frame.dart';

/// Reads the Commons photos with qr_code_vision's camera path
/// (`scanRgbaBytes`, one fresh `QrCode` per photo, so no cached content)
/// and prints the labeled codes it reads, its crashes and its latency:
/// `dart run bin/compare.dart ../../quail/test/photo_corpus`.
void main(List<String> args) {
  final dir = args.single;
  final (ids, labels, _) = loadCommons(dir);
  final times = <int>[];
  var photos = 0;
  var crashes = 0;
  var unlabeled = 0;
  for (final id in ids) {
    final frame = readPgm('$dir/.cache/commons/$id.pgm');
    final rgba = Uint8List(frame.width * frame.height * 4);
    for (var i = 0; i < frame.width * frame.height; i++) {
      rgba
        ..[i * 4] = frame.pixels[i]
        ..[i * 4 + 1] = frame.pixels[i]
        ..[i * 4 + 2] = frame.pixels[i]
        ..[i * 4 + 3] = 255;
    }
    final code = QrCode();
    final watch = Stopwatch()..start();
    try {
      code.scanRgbaBytes(rgba, frame.width, frame.height);
    } on Object {
      crashes++;
    }
    times.add(watch.elapsedMicroseconds);
    final text = code.content?.text;
    if (text == null || text.isEmpty) {
      continue;
    }
    final hash = sha256.convert(utf8.encode(text)).toString();
    final hit = labels[id]?.contains(hash) ?? false;
    photos += hit ? 1 : 0;
    unlabeled += hit ? 0 : 1;
  }
  times.sort();
  String ms(double q) =>
      (times[((times.length - 1) * q).round()] / 1000).toStringAsFixed(1);
  stdout.writeln(
    '| qr_code_vision 0.1.2 | $photos | $photos | $unlabeled | $crashes '
    '| ${ms(0.5)} ms | ${ms(0.95)} ms |',
  );
}
