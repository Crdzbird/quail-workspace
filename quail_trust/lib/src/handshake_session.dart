import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:quail_trust/src/handshake_format.dart';
import 'package:quail_trust/src/seal_format.dart';

const List<int> _nonce = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0];

bool _before(List<int> a, List<int> b) {
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return a[i] < b[i];
    }
  }
  return false;
}

/// The keys of a handshake between the [own] and [peer] public keys
/// (ADR 0075): HKDF-SHA256 of their X25519 secret, salted with both keys
/// in byte order, gives a ChaCha20-Poly1305 key for each direction and
/// the six digits both screens show. Returns the sending key, the
/// receiving key and the digits.
Future<(SecretKey, SecretKey, String)> handshakeSession(
  SimpleKeyPair pair,
  List<int> own,
  List<int> peer,
) async {
  final shared = await X25519().sharedSecretKey(
    keyPair: pair,
    remotePublicKey: SimplePublicKey(peer, type: KeyPairType.x25519),
  );
  final first = _before(own, peer);
  final okm =
      await (await Hkdf(hmac: Hmac.sha256(), outputLength: 68).deriveKey(
        secretKey: shared,
        nonce: first ? [...own, ...peer] : [...peer, ...own],
        info: utf8.encode('quail-hs-v1'),
      )).extractBytes();
  final (low, high) = (
    SecretKey(okm.sublist(0, 32)),
    SecretKey(okm.sublist(32, 64)),
  );
  final n = ((okm[64] * 256 + okm[65]) * 256 + okm[66]) * 256 + okm[67];
  final digits = (n % 1000000).toString().padLeft(6, '0');
  return first ? (low, high, digits) : (high, low, digits);
}

/// The confirm code: the [own] key and [payload] encrypted with [key].
Future<String> confirmCode(SecretKey key, List<int> own, String payload) async {
  final box = await sealCipher.encrypt(
    utf8.encode(payload),
    secretKey: key,
    nonce: _nonce,
    aad: [handshakeVersion, confirmType, ...own],
  );
  return handshakeCode(confirmType, [
    ...own,
    ...box.cipherText,
    ...box.mac.bytes,
  ]);
}

/// The payload of a confirm [body] from [peer], or null when it does not
/// authenticate with [key].
Future<String?> openConfirm(
  SecretKey key,
  List<int> peer,
  List<int> body,
) async {
  final box = SecretBox(
    body.sublist(32, body.length - 16),
    nonce: _nonce,
    mac: Mac(body.sublist(body.length - 16)),
  );
  try {
    final clear = await sealCipher.decrypt(
      box,
      secretKey: key,
      aad: [handshakeVersion, confirmType, ...peer],
    );
    return utf8.decode(clear);
  } on SecretBoxAuthenticationError {
    return null;
  } on FormatException {
    return null;
  }
}
