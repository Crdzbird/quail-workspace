import 'package:cryptography/cryptography.dart';
import 'package:quail_trust/src/key_id.dart';
import 'package:quail_trust/src/qr_trust_result.dart';
import 'package:quail_trust/src/qr_trust_status.dart';
import 'package:quail_trust/src/sig_format.dart';

/// The public keys an app trusts, by name, and the check of scanned
/// payloads against them (ADR 0054).
final class QrTrust {
  /// Trusts [keys], a name per 32 byte Ed25519 public key.
  factory(Map<String, List<int>> keys) = QrTrust._;

  new _(this.keys);

  /// Trusted public keys by signer name.
  final Map<String, List<int>> keys;

  Map<String, (String, List<int>)>? _byId;

  Future<Map<String, (String, List<int>)>> _ids() async => _byId ??= {
    for (final MapEntry(:key, :value) in keys.entries)
      await keyIdOf(value): (key, value),
  };

  /// Checks [scanned]: unsigned, verified, signed by an unknown key, or
  /// forged.
  Future<QrTrustResult> verify(String scanned) async {
    final parts = detach(scanned);
    if (parts == null) {
      return QrTrustResult(QrTrustStatus.unsigned, payload: scanned);
    }
    final (payload, keyId, sig) = parts;
    final known = (await _ids())[keyId];
    if (known == null) {
      return QrTrustResult(
        QrTrustStatus.unknownSigner,
        payload: payload,
        keyId: keyId,
      );
    }
    final (name, public) = known;
    final bytes = unb64(sig);
    final ok =
        bytes != null &&
        bytes.length == 64 &&
        await Ed25519().verify(
          signedMessage(keyId, payload),
          signature: Signature(
            bytes,
            publicKey: SimplePublicKey(public, type: KeyPairType.ed25519),
          ),
        );
    return QrTrustResult(
      ok ? QrTrustStatus.verified : QrTrustStatus.forged,
      payload: payload,
      signer: name,
      keyId: keyId,
    );
  }
}
