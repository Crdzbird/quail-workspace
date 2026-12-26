import 'package:quail_trust/src/handshake_format.dart';
import 'package:quail_trust/src/qr_handshake_failure.dart';

/// What is wrong with the other phone's [key] (ADR 0075): this phone's
/// [own] key reflected back, or a key that does not match the [commit]
/// of the offer scanned before; null when it can be accepted.
Future<QrHandshakeFailure?> peerProblem(
  List<int> key,
  List<int> own,
  List<int>? commit,
) async {
  if (sameBytes(key, own)) {
    return QrHandshakeFailure.reflected;
  }
  return commit != null && !sameBytes(await commitTo(key), commit)
      ? QrHandshakeFailure.keyMismatch
      : null;
}
