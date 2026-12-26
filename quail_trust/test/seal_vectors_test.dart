import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:quail_trust/src/base45.dart';
import 'package:test/test.dart';

List<int> _hex(String h) => [
  for (var i = 0; i < h.length; i += 2)
    int.parse(h.substring(i, i + 2), radix: 16),
];

void main() {
  test('X25519 matches RFC 7748 section 6.1', () async {
    final alice = await X25519().newKeyPairFromSeed(
      _hex('77076d0a7318a57d3c16c17251b26645df4c2f87ebc0992ab177fba51db92c2a'),
    );
    expect(
      (await alice.extractPublicKey()).bytes,
      _hex('8520f0098930a754748b7ddcb43ef75a0dbf3a0d26381af4eba4a98eaa9b4e6a'),
    );
    final bob = SimplePublicKey(
      _hex('de9edb7d7b7dc1b4d35b61c2ece435373f8343c85b78674dadfc7e146f882b4f'),
      type: KeyPairType.x25519,
    );
    final shared = await X25519().sharedSecretKey(
      keyPair: alice,
      remotePublicKey: bob,
    );
    expect(
      await shared.extractBytes(),
      _hex('4a5d9d5ba4ce2de1728e3bf480350f25e07e21c947d19e3376f09b3c1e161742'),
    );
  });

  test('HKDF-SHA256 matches RFC 5869 test 1', () async {
    final okm = await Hkdf(hmac: Hmac.sha256(), outputLength: 42).deriveKey(
      secretKey: SecretKey(List.filled(22, 0x0b)),
      nonce: _hex('000102030405060708090a0b0c'),
      info: _hex('f0f1f2f3f4f5f6f7f8f9'),
    );
    expect(
      await okm.extractBytes(),
      _hex(
        '3cb25f25faacd57a90434f64d0362f2a2d2d0a90cf1a5a4c5db02d56ecc4c5bf'
        '34007208d5b887185865',
      ),
    );
  });

  test('Base45 matches RFC 9285 and round trips every byte', () {
    for (final (text, encoded) in [
      ('AB', 'BB8'),
      ('Hello!!', '%69 VD92EX0'),
      ('base-45', 'UJCLQE7W581'),
      ('ietf!', 'QED8WEX0'),
    ]) {
      expect(base45Encode(utf8.encode(text)), encoded);
      expect(utf8.decode(base45Decode(encoded)!), text);
    }
    final bytes = [for (var i = 0; i < 256; i++) i, 255];
    expect(base45Decode(base45Encode(bytes)), bytes);
    for (final bad in ['A', 'ab0', ':::', '::', 'GGW']) {
      expect(base45Decode(bad), isNull, reason: bad);
    }
  });
}
