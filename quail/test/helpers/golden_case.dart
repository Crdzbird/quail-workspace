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

/// FNV-1a 64-bit hash of [bytes] as 16 hex digits. Computed on 16-bit
/// limbs, so it gives the same digits on the VM and in a browser, where
/// integers are doubles.
String fnv1a64(List<int> bytes) {
  final h = [0x2325, 0x8422, 0x9ce4, 0xcbf2];
  for (final b in bytes) {
    h[0] ^= b & 0xff;
    final r = [0, 0, 0, 0];
    var carry = 0;
    for (var i = 0; i < 4; i++) {
      final t = h[i] * 0x1b3 + carry;
      r[i] = t & 0xffff;
      carry = t >> 16;
    }
    r[2] += (h[0] << 8) & 0xffff;
    r[3] += ((h[1] << 8) & 0xffff) | (h[0] >> 8);
    carry = 0;
    for (var i = 0; i < 4; i++) {
      final t = r[i] + carry;
      h[i] = t & 0xffff;
      carry = t >> 16;
    }
  }
  return [for (final limb in h.reversed) limb.toRadixString(16).padLeft(4, '0')]
      .join();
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
