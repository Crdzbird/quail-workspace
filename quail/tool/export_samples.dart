import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:quail/src/native/native_encode.dart';
import 'package:quail/src/reference/ecc_level.dart';
import 'package:quail/src/reference/encode_options.dart';

import '../test/helpers/random_payload.dart';

/// Writes random text symbols from the C++ core as PGM images plus a
/// manifest, for decoding by an independent decoder:
/// `dart run tool/export_samples.dart <out dir> [count] [seed]`.
void main(List<String> args) {
  final out = Directory(args.first)..createSync(recursive: true);
  final count = args.length > 1 ? int.parse(args[1]) : 1000;
  final rng = Random(args.length > 2 ? int.parse(args[2]) : 7);
  final manifest = StringBuffer();
  const kinds = [
    PayloadKind.numeric,
    PayloadKind.alphanumeric,
    PayloadKind.ascii,
    PayloadKind.mixed,
    PayloadKind.unicode,
  ];
  for (var i = 0; i < count; i++) {
    final kind = kinds[rng.nextInt(kinds.length)];
    final payload = randomPayload(rng, kind, 1 + rng.nextInt(600));
    final options = EncodeOptions(
      ecc: EccLevel.values[rng.nextInt(4)],
      minVersion: 1 + rng.nextInt(40),
    );
    try {
      final s = nativeEncode(payload, options);
      const scale = 4;
      final side = (s.size + 8) * scale;
      final pixels = List.filled(side * side, 255);
      for (var p = 0; p < side * side; p++) {
        final x = p % side ~/ scale - 4;
        final y = p ~/ side ~/ scale - 4;
        final inside = x >= 0 && y >= 0 && x < s.size && y < s.size;
        pixels[p] = inside && s.modules[y * s.size + x] == 1 ? 0 : 255;
      }
      File('${out.path}/$i.pgm').writeAsBytesSync([
        ...ascii.encode('P5\n$side $side\n255\n'),
        ...pixels,
      ]);
      manifest.writeln(
        '$i ${s.version} ${s.ecc.name} ${base64.encode(payload)}',
      );
    } on Exception {
      continue;
    }
  }
  File('${out.path}/manifest.txt').writeAsStringSync(manifest.toString());
}
