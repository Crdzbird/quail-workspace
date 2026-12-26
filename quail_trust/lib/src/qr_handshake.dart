import 'package:cryptography/cryptography.dart';
import 'package:quail_trust/src/handshake_check.dart';
import 'package:quail_trust/src/handshake_format.dart';
import 'package:quail_trust/src/handshake_session.dart';
import 'package:quail_trust/src/qr_handshake_failure.dart';
import 'package:quail_trust/src/qr_handshake_step.dart';

/// One phone's side of an offline exchange (ADR 0075): it shows [code]
/// and scans the other phone's. Both show the same six [digits] unless
/// someone is in the middle; trust [received] only after they match.
final class QrHandshake {
  new _(this.payload, this._pair, this._own, this._code);

  /// Starts a handshake that sends [payload]. [seed] fixes the key, for
  /// tests and demos only.
  static Future<QrHandshake> start(String payload, {List<int>? seed}) async {
    final pair = await (seed == null
        ? X25519().newKeyPair()
        : X25519().newKeyPairFromSeed(seed));
    final own = (await pair.extractPublicKey()).bytes;
    final offer = handshakeCode(offerType, await commitTo(own));
    return QrHandshake._(payload, pair, own, offer);
  }

  /// The text this phone sends.
  final String payload;

  final SimpleKeyPair _pair;
  final List<int> _own;
  String _code;
  List<int>? _commit;
  List<int>? _peer;
  SecretKey? _receive;
  QrHandshakeStep _step = QrHandshakeStep.offer;
  QrHandshakeFailure? _failure;
  String? _digits;
  String? _received;

  /// The code to show now.
  String get code => _code;

  /// Where this phone is.
  QrHandshakeStep get step => _step;

  /// Why it stopped, when [step] is failed.
  QrHandshakeFailure? get failure => _failure;

  /// The six digits to compare, once the other key is known.
  String? get digits => _digits;

  /// The other phone's payload, once its confirm code is read.
  String? get received => _received;

  /// Reads [text] scanned from the other phone and returns the new step.
  /// Codes that are not handshake codes, and repeats, change nothing.
  /// Await each scan before the next.
  Future<QrHandshakeStep> scan(String text) async {
    final message = readHandshake(text);
    if (message == null || _step.index > QrHandshakeStep.confirm.index) {
      return _step;
    }
    final (type, body) = message;
    if (type == offerType) {
      _commit ??= _peer == null ? body : null;
      _code = _peer == null ? handshakeCode(answerType, _own) : _code;
      return _step = _peer == null ? QrHandshakeStep.answer : _step;
    }
    final key = body.sublist(0, 32);
    final why = _peer == null ? await _accept(key) : null;
    if (why != null || !sameBytes(_peer!, key)) {
      return _stop(why ?? QrHandshakeFailure.tampered);
    }
    if (type == answerType) {
      return _step;
    }
    _received = await openConfirm(_receive!, key, body);
    return _received == null
        ? _stop(QrHandshakeFailure.tampered)
        : _step = QrHandshakeStep.done;
  }

  Future<QrHandshakeFailure?> _accept(List<int> key) async {
    final why = await peerProblem(key, _own, _commit);
    if (why == null) {
      final (send, receive, digits) = await handshakeSession(_pair, _own, key);
      _peer = key;
      _receive = receive;
      _digits = digits;
      _code = await confirmCode(send, _own, payload);
      _step = QrHandshakeStep.confirm;
    }
    return why;
  }

  QrHandshakeStep _stop(QrHandshakeFailure why) {
    _failure = why;
    return _step = QrHandshakeStep.failed;
  }
}
