import 'package:quail_trust/src/base45.dart';
import 'package:quail_trust/src/qr_share.dart';
import 'package:quail_trust/src/qr_share_status.dart';
import 'package:quail_trust/src/share_format.dart';

bool _malformed(List<int>? b) =>
    b == null ||
    b.length < shareHeader + shareTag + shareCheck ||
    b[0] != shareVersion ||
    b[5] < 2 ||
    b[5] > b[6] ||
    b[7] < 1 ||
    b[7] > b[6];

/// [scanned] as a share (ADR 0084), or why it is not one: notShare,
/// malformed or damaged, with a null share.
(QrShareStatus?, QrShare?) readShare(String scanned) {
  if (!scanned.startsWith(sharePrefix)) {
    return (QrShareStatus.notShare, null);
  }
  final b = base45Decode(scanned.substring(sharePrefix.length));
  if (b == null || _malformed(b)) {
    return (QrShareStatus.malformed, null);
  }
  final body = b.sublist(0, b.length - shareCheck);
  final check = shareChecksum(body);
  for (var i = 0; i < shareCheck; i++) {
    if (check[i] != b[body.length + i]) {
      return (QrShareStatus.damaged, null);
    }
  }
  final share = QrShare(
    id: b[1] << 24 | b[2] << 16 | b[3] << 8 | b[4],
    threshold: b[5],
    count: b[6],
    index: b[7],
    values: body.sublist(shareHeader),
  );
  return (null, share);
}
