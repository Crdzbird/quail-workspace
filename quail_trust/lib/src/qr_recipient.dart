import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:quail_trust/src/base45.dart';
import 'package:quail_trust/src/qr_seal_result.dart';
import 'package:quail_trust/src/qr_seal_status.dart';
import 'package:quail_trust/src/seal_format.dart';

/// The holder of an X25519 key who opens sealed payloads (ADR 0069). Keep
/// the seed secret; give senders the [publicKey].
final class QrRecipient {
  new _(this._keyPair, this.publicKey, this._id);

  final SimpleKeyPair _keyPair;

  /// The 32 byte public key, for `QrSealer`.
  final List<int> publicKey;

  final List<int> _id;

  /// A recipient from a secret 32 byte [seed].
  static Future<QrRecipient> fromSeed(List<int> seed) =>
      X25519().newKeyPairFromSeed(seed).then(_of);

  /// A recipient with a new random key; save its seed with [seed].
  static Future<QrRecipient> generate() => X25519().newKeyPair().then(_of);

  static Future<QrRecipient> _of(SimpleKeyPair pair) async {
    final public = (await pair.extractPublicKey()).bytes;
    return QrRecipient._(pair, public, await sealKeyId(public));
  }

  /// The secret seed, to store safely and restore with [fromSeed].
  Future<List<int>> seed() => _keyPair.extractPrivateKeyBytes();

  /// Opens [scanned]: the payload when it was sealed to this key and is
  /// unchanged, or why not.
  Future<QrSealResult> open(String scanned) async {
    if (!scanned.startsWith(sealPrefix)) {
      return const QrSealResult(QrSealStatus.notSealed);
    }
    final bytes = base45Decode(scanned.substring(sealPrefix.length));
    if (bytes == null ||
        bytes.length < sealHeader + sealTag ||
        bytes[0] != sealVersion) {
      return const QrSealResult(QrSealStatus.malformed);
    }
    if (!_sameId(bytes.sublist(1, 5))) {
      return const QrSealResult(QrSealStatus.notForYou);
    }
    final ephemeral = bytes.sublist(5, sealHeader);
    final shared = await X25519().sharedSecretKey(
      keyPair: _keyPair,
      remotePublicKey: SimplePublicKey(ephemeral, type: KeyPairType.x25519),
    );
    final (key, nonce) = await sealKey(shared, ephemeral, publicKey);
    final box = SecretBox(
      bytes.sublist(sealHeader, bytes.length - sealTag),
      nonce: nonce,
      mac: Mac(bytes.sublist(bytes.length - sealTag)),
    );
    try {
      final clear = await sealCipher.decrypt(
        box,
        secretKey: key,
        aad: bytes.sublist(0, sealHeader),
      );
      return QrSealResult(QrSealStatus.opened, payload: utf8.decode(clear));
    } on SecretBoxAuthenticationError {
      return const QrSealResult(QrSealStatus.tampered);
    }
  }

  bool _sameId(List<int> id) =>
      [for (var i = 0; i < 4; i++) id[i] == _id[i]].every((same) => same);
}
