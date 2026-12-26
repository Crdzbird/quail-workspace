import 'dart:io';
import 'dart:math';

import 'package:quail/quail.dart';
import 'package:quail_trust/quail_trust.dart';
import 'package:quail_trust/src/shamir.dart';

const int _runs = 20000;

double _chi(List<int> cells) {
  final e = _runs / cells.length;
  return cells.fold(0, (sum, c) => sum + (c - e) * (c - e) / e);
}

/// Share sizes and the secrecy statistic of shared-secret codes
/// (ADR 0084): `dart run tool/share_study.dart`. For payloads of several
/// lengths, the characters and QR version (level M) of a 3 of 5 share
/// against the plain payload; then, for 20,000 splits of a one byte
/// secret, the chi-square of the high nibbles of shares 1 and 2 against
/// uniform (255 degrees of freedom), and the time to split and restore.
Future<void> main() async {
  await Quail.initialize();
  const encoder = QrEncoder();
  for (final length in [16, 48, 100, 200, 400]) {
    final payload = List.generate(length, (i) => 'abcdefghij'[i % 10]).join();
    final share = shareSecret(payload, threshold: 3, count: 5).first;
    stdout.writeln(
      '$length chars: share ${share.length} chars, version '
      '${encoder.encode(share).version}, plain '
      '${encoder.encode(payload).version}',
    );
  }
  for (final secret in [0x00, 0x41, 0xFF]) {
    final random = Random(secret + 1);
    final cells = List.filled(256, 0);
    for (var run = 0; run < _runs; run++) {
      final s = shamirSplit([secret], 3, 5, random);
      cells[(s[0][0] >> 4) * 16 + (s[1][0] >> 4)]++;
    }
    stdout.writeln(
      'secret $secret: chi-square ${_chi(cells).toStringAsFixed(1)}',
    );
  }
  final watch = Stopwatch()..start();
  final payload = List.filled(400, 'x').join();
  for (var i = 0; i < 100; i++) {
    final shares = shareSecret(payload, threshold: 3, count: 5);
    combineShares(shares.sublist(2));
  }
  stdout.writeln(
    '400 chars, split and restore: ${watch.elapsedMicroseconds / 100} us',
  );
}
