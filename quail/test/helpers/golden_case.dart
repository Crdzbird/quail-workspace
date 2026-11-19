import 'dart:convert';

import 'package:quail/src/reference/ecc_level.dart';
import 'package:quail/src/reference/eci_policy.dart';
import 'package:quail/src/reference/encode_options.dart';

/// One line of `test/goldens/encoder.txt`.
typedef GoldenCase = ({
  EncodeOptions options,
  bool binary,
  List<int> payload,
  String expected,
});

/// FNV-1a 64-bit hash of [bytes] as 16 hex digits (Dart VM only).
String fnv1a64(List<int> bytes) {
  var hash = 0xcbf29ce4 << 32 | 0x84222325;
  const prime = (1 << 40) + 0x1b3;
  for (final b in bytes) {
    hash = (hash ^ b) * prime;
  }
  return BigInt.from(hash).toUnsigned(64).toRadixString(16).padLeft(16, '0');
}

/// Parses a golden line: options, binary flag, hex payload, then the
/// expected `version ecc mask hash`.
GoldenCase parseGolden(String line) {
  final f = line.split(' ');
  return (
    options: EncodeOptions(
      ecc: EccLevel.values[int.parse(f[0])],
      minVersion: int.parse(f[1]),
      maxVersion: int.parse(f[2]),
      mask: int.parse(f[3]),
      boostEcc: f[4] == '1',
      eci: EciPolicy.values[int.parse(f[5])],
    ),
    binary: f[6] == '1',
    payload: [
      for (var i = 0; i < f[7].length; i += 2)
        int.parse(f[7].substring(i, i + 2), radix: 16),
    ],
    expected: f.sublist(8).join(' '),
  );
}

/// Formats the inputs of a golden line.
String goldenInputs(
  EncodeOptions o, {
  required bool binary,
  required List<int> payload,
}) {
  final hex = payload.isEmpty
      ? '-'
      : [for (final b in payload) b.toRadixString(16).padLeft(2, '0')].join();
  return '${o.ecc.index} ${o.minVersion} ${o.maxVersion} ${o.mask} '
      '${o.boostEcc ? 1 : 0} ${o.eci.index} ${binary ? 1 : 0} $hex';
}

/// UTF-8 bytes of [text].
List<int> bytesOf(String text) => utf8.encode(text);
