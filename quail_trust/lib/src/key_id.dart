import 'package:cryptography/cryptography.dart';
import 'package:quail_trust/src/sig_format.dart';

/// The 8 character id of an Ed25519 [publicKey]: the first 6 bytes of its
/// SHA-256, base64url.
Future<String> keyIdOf(List<int> publicKey) async {
  final hash = await Sha256().hash(publicKey);
  return b64(hash.bytes.sublist(0, 6));
}
