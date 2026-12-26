import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:quail_trust/src/base45.dart';
import 'package:quail_trust/src/seal_format.dart';

/// Seals payloads to one recipient's X25519 public key (ADR 0069), so
/// only the holder of the matching `QrRecipient` can read them.
final class QrSealer {
  /// A sealer for the 32 byte X25519 [recipientKey].
  const factory(List<int> recipientKey) = QrSealer._;

  const new _(this.recipientKey);

  /// The recipient's public key.
  final List<int> recipientKey;

  /// [payload] encrypted with a new ephemeral key: `QSEAL:` and the
  /// Base45 of version, recipient key id, ephemeral public key,
  /// ciphertext and tag.
  Future<String> seal(String payload) async {
    final ephemeral = await X25519().newKeyPair();
    final public = (await ephemeral.extractPublicKey()).bytes;
    final shared = await X25519().sharedSecretKey(
      keyPair: ephemeral,
      remotePublicKey: SimplePublicKey(recipientKey, type: KeyPairType.x25519),
    );
    final (key, nonce) = await sealKey(shared, public, recipientKey);
    final header = [sealVersion, ...await sealKeyId(recipientKey), ...public];
    final box = await sealCipher.encrypt(
      utf8.encode(payload),
      secretKey: key,
      nonce: nonce,
      aad: header,
    );
    final bytes = [...header, ...box.cipherText, ...box.mac.bytes];
    return '$sealPrefix${base45Encode(bytes)}';
  }
}
