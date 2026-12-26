import 'package:quail_trust/quail_trust.dart';
import 'package:quail_trust/src/base45.dart';
import 'package:quail_trust/src/share_format.dart';
import 'package:test/test.dart';

const String _payload = 'Board vote passed; release code 5521-ALPHA';

String _edit(String share, int at, {int flip = 0x10, bool fixCheck = false}) {
  final b = base45Decode(share.substring(7))!;
  final body = b.sublist(0, b.length - 4);
  body[at] ^= flip;
  final check = fixCheck ? shareChecksum(body) : b.sublist(b.length - 4);
  return 'QSHARE:${base45Encode([...body, ...check])}';
}

QrShareStatus _status(List<String> shares) => combineShares(shares).status;

void main() {
  late final shares = shareSecret(_payload, threshold: 3, count: 5);

  test('a changed share is caught by its checksum', () {
    final bad = _edit(shares[1], 12);
    expect(QrShare.parse(bad), isNull);
    expect(_status([shares[0], bad, shares[2]]), QrShareStatus.damaged);
    final r = combineShares([shares[0], bad, shares[2], shares[3]]);
    expect((r.status, r.payload), (QrShareStatus.restored, _payload));
  });

  test('a forged share with a valid checksum is caught by the tag', () {
    final forged = _edit(shares[1], 12, fixCheck: true);
    expect(QrShare.parse(forged), isNotNull);
    expect(_status([shares[0], forged, shares[2]]), QrShareStatus.tampered);
    final header = _edit(shares[1], 7, flip: 6, fixCheck: true);
    expect(_status([shares[0], header, shares[2]]), QrShareStatus.tampered);
    final r = combineShares([shares[0], forged, shares[2], shares[4]]);
    expect((r.status, r.payload), (QrShareStatus.restored, _payload));
  });

  test('shares of two splits are not mixed', () {
    final other = shareSecret(_payload, threshold: 3, count: 5);
    expect(_status([shares[0], other[1], shares[2]]), QrShareStatus.mixed);
    final r = combineShares([shares[0], other[1], shares[2], shares[3]]);
    expect((r.status, r.payload), (QrShareStatus.restored, _payload));
    expect(_status([other[0], shares[1]]), QrShareStatus.mixed);
  });

  test('cut, unknown and foreign texts are refused', () {
    final cut = shares[0].substring(0, 30);
    expect(_status([cut, shares[1]]), QrShareStatus.malformed);
    expect(_status([shares[0].substring(0, 8)]), QrShareStatus.malformed);
    final b = base45Decode(shares[0].substring(7))!;
    for (final (at, value) in [(0, 2), (5, 1), (5, 6), (7, 0), (7, 6)]) {
      final body = b.sublist(0, b.length - 4)..[at] = value;
      final text = 'QSHARE:${base45Encode([...body, ...shareChecksum(body)])}';
      expect(QrShare.parse(text), isNull);
      expect(_status([text]), QrShareStatus.malformed);
    }
    expect(_status(['https://example.com']), QrShareStatus.notShare);
    expect(_status([]), QrShareStatus.tooFew);
    expect(combineShares(['QSHARE:']).threshold, 0);
  });
}
