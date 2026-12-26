import 'package:quail_trust/quail_trust.dart';
import 'package:quail_trust/src/gf256.dart';
import 'package:test/test.dart';

const String _payload = 'Vault 7: 31-18-44, blue key. Gr\u00fc\u00dfe!';

Iterable<List<int>> _subsets(int n, int k, [int start = 0]) sync* {
  if (k == 0) {
    yield const [];
    return;
  }
  for (var i = start; i < n; i++) {
    for (final rest in _subsets(n, k - 1, i + 1)) {
      yield [i, ...rest];
    }
  }
}

void main() {
  test('GF(256) multiplies as AES does and divides back', () {
    expect(gfMul(0x57, 0x83), 0xC1);
    expect(gfMul(0x53, 0xCA), 1);
    for (var a = 0; a < 256; a++) {
      for (var b = 1; b < 256; b++) {
        expect(gfDiv(gfMul(a, b), b), a);
      }
    }
  });

  test('every set of k shares restores, every set of k - 1 does not', () {
    var sets = 0;
    for (var n = 2; n <= 6; n++) {
      for (var k = 2; k <= n; k++) {
        final shares = shareSecret(_payload, threshold: k, count: n);
        expect(shares.toSet(), hasLength(n));
        for (final pick in _subsets(n, k)) {
          final chosen = [for (final i in pick.reversed) shares[i]];
          final r = combineShares([...chosen, chosen.first]);
          expect((r.status, r.payload), (QrShareStatus.restored, _payload));
          expect((r.shares, r.threshold), (k, k));
          sets++;
        }
        for (final pick in _subsets(n, k - 1)) {
          final r = combineShares([for (final i in pick) shares[i]]);
          expect((r.status, r.payload), (QrShareStatus.tooFew, null));
          expect((r.shares, r.threshold), (k - 1, k));
        }
        final all = combineShares(shares);
        expect((all.status, all.payload), (QrShareStatus.restored, _payload));
      }
    }
    expect(sets, 99);
  });

  test('shares describe themselves and splits differ', () {
    final a = shareSecret('ticket 42', threshold: 3, count: 5);
    final b = shareSecret('ticket 42', threshold: 3, count: 5);
    expect(a.first, startsWith('QSHARE:'));
    expect(a.first, isNot(b.first));
    final share = QrShare.parse(a[3])!;
    expect(
      (share.threshold, share.count, share.index, share.values.length),
      (3, 5, 4, 9 + 8),
    );
    expect(share.sameSplit(QrShare.parse(a[0])!), isTrue);
    expect(share.sameSplit(QrShare.parse(b[0])!), isFalse);
    expect(a.first.length, 7 + (8 + 17 + 4) * 3 ~/ 2 + 1);
  });

  test('threshold and count are checked', () {
    expect(() => shareSecret('x', threshold: 1, count: 3), throwsArgumentError);
    expect(() => shareSecret('x', threshold: 4, count: 3), throwsArgumentError);
    expect(
      () => shareSecret('x', threshold: 2, count: 256),
      throwsArgumentError,
    );
    expect(shareSecret('', threshold: 255, count: 255), hasLength(255));
  });
}
