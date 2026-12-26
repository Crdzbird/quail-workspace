import 'dart:convert';

import 'package:cryptography/cryptography.dart';

/// The text that starts every sealed payload (ADR 0069).
const String sealPrefix = 'QSEAL:';

/// The format version, the first byte.
const int sealVersion = 1;

/// Bytes before the ciphertext: version, key id and ephemeral key.
const int sealHeader = 37;

/// Bytes of the Poly1305 tag.
const int sealTag = 16;

/// The cipher of sealed payloads.
final Cipher sealCipher = Chacha20.poly1305Aead();

/// The 4 byte id of an X25519 [publicKey]: the start of its SHA-256.
Future<List<int>> sealKeyId(List<int> publicKey) async =>
    (await Sha256().hash(publicKey)).bytes.sublist(0, 4);

/// The ChaCha20-Poly1305 key and nonce for a sealed payload: HKDF-SHA256
/// of the X25519 [shared] secret, salted with the [ephemeral] and the
/// [recipient] public keys.
Future<(SecretKey, List<int>)> sealKey(
  SecretKey shared,
  List<int> ephemeral,
  List<int> recipient,
) async {
  final okm = await Hkdf(hmac: Hmac.sha256(), outputLength: 44).deriveKey(
    secretKey: shared,
    nonce: [...ephemeral, ...recipient],
    info: utf8.encode('quail-seal-v1'),
  );
  final bytes = await okm.extractBytes();
  return (SecretKey(bytes.sublist(0, 32)), bytes.sublist(32));
}
