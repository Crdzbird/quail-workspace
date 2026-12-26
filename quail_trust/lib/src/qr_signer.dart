import 'package:cryptography/cryptography.dart';
import 'package:quail_trust/src/key_id.dart';
import 'package:quail_trust/src/sig_format.dart';

/// Signs QR payloads with an Ed25519 key (ADR 0054). Keep the seed secret;
/// give scanners the [publicKey].
final class QrSigner {
  new _(this._keyPair, this.publicKey, this.keyId);

  final SimpleKeyPair _keyPair;

  /// The 32 byte public key.
  final List<int> publicKey;

  /// Short id of [publicKey], carried in signed payloads.
  final String keyId;

  /// A signer from a secret 32 byte [seed].
  static Future<QrSigner> fromSeed(List<int> seed) =>
      Ed25519().newKeyPairFromSeed(seed).then(_of);

  /// A signer with a new random key; save its seed with [seed].
  static Future<QrSigner> generate() => Ed25519().newKeyPair().then(_of);

  static Future<QrSigner> _of(SimpleKeyPair pair) async {
    final public = (await pair.extractPublicKey()).bytes;
    return QrSigner._(pair, public, await keyIdOf(public));
  }

  /// The secret seed, to store safely and restore with [fromSeed].
  Future<List<int>> seed() => _keyPair.extractPrivateKeyBytes();

  /// [payload] with its signature appended.
  Future<String> sign(String payload) async {
    final signature = await Ed25519().sign(
      signedMessage(keyId, payload),
      keyPair: _keyPair,
    );
    return attach(payload, keyId, b64(signature.bytes));
  }
}
