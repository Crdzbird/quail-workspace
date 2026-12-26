import 'dart:convert';

import 'package:quail_trust/src/qr_share.dart';
import 'package:quail_trust/src/qr_share_result.dart';
import 'package:quail_trust/src/qr_share_status.dart';
import 'package:quail_trust/src/read_share.dart';
import 'package:quail_trust/src/shamir.dart';
import 'package:quail_trust/src/share_format.dart';

Iterable<List<QrShare>> _subsets(List<QrShare> from, int k, int start) sync* {
  if (k == 0) {
    yield const [];
    return;
  }
  for (var i = start; i <= from.length - k; i++) {
    for (final rest in _subsets(from, k - 1, i + 1)) {
      if (rest.every((s) => s.index != from[i].index)) {
        yield [from[i], ...rest];
      }
    }
  }
}

String? _restore(List<QrShare> shares) {
  final secret = shamirCombine([for (final s in shares) (s.index, s.values)]);
  final payload = secret.sublist(0, secret.length - shareTag);
  final tag = payloadTag(payload);
  for (var i = 0; i < shareTag; i++) {
    if (tag[i] != secret[payload.length + i]) {
      return null;
    }
  }
  return utf8.decode(payload, allowMalformed: true);
}

/// The payload behind [scanned] shares (ADR 0084), in any order and with
/// repeats. Shares that are not valid, or belong to another split than
/// the first valid one, are skipped; when no set of threshold shares
/// restores a payload whose tag matches, the result says why.
QrShareResult combineShares(Iterable<String> scanned) {
  final valid = <QrShare>[];
  QrShareStatus? problem;
  for (final text in scanned.toSet()) {
    final (status, share) = readShare(text);
    final first = valid.firstOrNull;
    if (share != null && (first == null || first.sameSplit(share))) {
      valid.add(share);
      continue;
    }
    problem ??= status ?? QrShareStatus.mixed;
  }
  final first = valid.firstOrNull;
  if (first == null) {
    return QrShareResult(problem ?? QrShareStatus.tooFew);
  }
  final distinct = valid.map((s) => s.index).toSet().length;
  final k = first.threshold;
  QrShareResult result(QrShareStatus status, {String? payload}) =>
      QrShareResult(status, payload: payload, shares: distinct, threshold: k);
  if (distinct < k) {
    return result(problem ?? QrShareStatus.tooFew);
  }
  for (final subset in _subsets(valid, k, 0)) {
    final payload = _restore(subset);
    if (payload != null) {
      return result(QrShareStatus.restored, payload: payload);
    }
  }
  return result(QrShareStatus.tampered);
}
