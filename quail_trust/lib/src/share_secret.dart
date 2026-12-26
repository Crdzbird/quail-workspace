import 'dart:convert';
import 'dart:math';

import 'package:quail_trust/src/base45.dart';
import 'package:quail_trust/src/shamir.dart';
import 'package:quail_trust/src/share_format.dart';

String _text(List<int> body) =>
    '$sharePrefix${base45Encode([...body, ...shareChecksum(body)])}';

/// [payload] split into [count] shares (ADR 0084), any [threshold] of
/// which restore it with `combineShares` while fewer reveal nothing but
/// its length. Each share is `QSHARE:` and the Base45 of version, a
/// random split id, threshold, count, index, the Shamir values over
/// GF(256) of the UTF-8 payload and an 8 byte tag, and a 4 byte checksum.
/// Coefficients and id come from `Random.secure`. Throws an
/// [ArgumentError] unless 2 <= [threshold] <= [count] <= 255.
List<String> shareSecret(
  String payload, {
  required int threshold,
  required int count,
}) {
  if (threshold < 2 || threshold > count || count > 255) {
    throw ArgumentError('needs 2 <= threshold <= count <= 255');
  }
  final random = Random.secure();
  final bytes = utf8.encode(payload);
  final secret = [...bytes, ...payloadTag(bytes)];
  final id = [for (var i = 0; i < 4; i++) random.nextInt(256)];
  final values = shamirSplit(secret, threshold, count, random);
  return [
    for (final (i, v) in values.indexed)
      _text([shareVersion, ...id, threshold, count, i + 1, ...v]),
  ];
}
