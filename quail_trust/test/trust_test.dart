import 'package:cryptography/cryptography.dart';
import 'package:quail_trust/quail_trust.dart';
import 'package:test/test.dart';

List<int> _hex(String h) => [
  for (var i = 0; i < h.length; i += 2)
    int.parse(h.substring(i, i + 2), radix: 16),
];

final List<int> _seed = List.generate(32, (i) => i * 7 + 3);

void main() {
  test('Ed25519 matches RFC 8032 test 1', () async {
    final pair = await Ed25519().newKeyPairFromSeed(
      _hex('9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60'),
    );
    final public = await pair.extractPublicKey();
    expect(
      public.bytes,
      _hex('d75a980182b10ab7d54bfed3c964073a0ee172f3daa62325af021a68f707511a'),
    );
    final sig = await Ed25519().sign(const [], keyPair: pair);
    expect(
      sig.bytes,
      _hex(
        'e5564300c360ac729086e2cc806e828a84877f1eb8e5d974d873e065224901555fb8'
        '821590a33bacc61e39701cf9b46bd25bf5f0595bbe24655141438e7a100b',
      ),
    );
  });

  test('signed links verify and keep a clean payload', () async {
    final signer = await QrSigner.fromSeed(_seed);
    final trust = QrTrust({'Quail Cafe': signer.publicKey});
    final signed = await signer.sign('https://example.com/menu');
    expect(signed, startsWith('https://example.com/menu#qs1.${signer.keyId}.'));
    final r = await trust.verify(signed);
    expect(r.status, QrTrustStatus.verified);
    expect((r.payload, r.signer), ('https://example.com/menu', 'Quail Cafe'));
    expect((await QrSigner.fromSeed(await signer.seed())).keyId, signer.keyId);
  });

  test('changes, strangers and plain codes are told apart', () async {
    final signer = await QrSigner.fromSeed(_seed);
    final trust = QrTrust({'Quail Cafe': signer.publicKey});
    final text = await signer.sign('TICKET 42\nRow B');
    expect(text.split('\n'), hasLength(3));
    expect((await trust.verify(text)).status, QrTrustStatus.verified);
    final changed = text.replaceFirst('42', '43');
    final forged = await trust.verify(changed);
    expect(
      (forged.status, forged.signer),
      (QrTrustStatus.forged, 'Quail Cafe'),
    );
    final stranger = await (await QrSigner.generate()).sign('TICKET 42');
    expect((await trust.verify(stranger)).status, QrTrustStatus.unknownSigner);
    expect(
      (await trust.verify('https://example.com')).status,
      QrTrustStatus.unsigned,
    );
    final linked = await signer.sign('https://example.com/a#top');
    expect(linked, contains('#top\nqs1.'));
    expect((await trust.verify(linked)).payload, 'https://example.com/a#top');
  });
}
