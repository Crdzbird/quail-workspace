import 'dart:io';
import 'dart:math';

import 'package:quail/src/native/native_encode.dart';
import 'package:quail/src/reference/ecc_level.dart';
import 'package:quail/src/reference/eci_policy.dart';
import 'package:quail/src/reference/encode_options.dart';

import '../test/helpers/golden_case.dart';
import '../test/helpers/random_payload.dart';

/// Writes test/goldens/encoder.txt from the C++ core. Run only when ADR 0005
/// rules change on purpose: `dart run tool/generate_goldens.dart`.
void main() {
  final rng = Random(0x474F4C44);
  final fixed = [
    'HELLO WORLD',
    '01234567',
    'https://example.com/path?q=1&r=two',
    'café 日本語 \u{1F426}',
    'WIFI:T:WPA;S:quail;P:secret;;',
    '0' * 7089,
  ];
  final lines = <String>[];
  void add(EncodeOptions o, List<int> payload, {bool binary = false}) {
    final s = nativeEncode(payload, o, binary: binary);
    final hash = fnv1a64(s.modules);
    lines.add(
      '${goldenInputs(o, binary: binary, payload: payload)} '
      '${s.version} ${s.ecc.index} ${s.mask} $hash',
    );
  }

  for (final text in fixed) {
    for (final ecc in EccLevel.values) {
      final o = EncodeOptions(ecc: ecc, boostEcc: false);
      if (text.length > 3000 && ecc != EccLevel.low) {
        continue;
      }
      add(o, bytesOf(text));
    }
  }
  for (var i = 0; i < 160; i++) {
    final kind = PayloadKind.values[rng.nextInt(PayloadKind.values.length)];
    final o = EncodeOptions(
      ecc: EccLevel.values[rng.nextInt(4)],
      minVersion: 1 + rng.nextInt(20),
      mask: rng.nextInt(9) - 1,
      boostEcc: rng.nextBool(),
      eci: EciPolicy.values[rng.nextInt(3)],
    );
    add(
      o,
      randomPayload(rng, kind, 1 + rng.nextInt(300)),
      binary: kind == PayloadKind.binary,
    );
  }
  File('test/goldens/encoder.txt').writeAsStringSync('${lines.join('\n')}\n');
  stdout.writeln('wrote ${lines.length} golden cases');
}
