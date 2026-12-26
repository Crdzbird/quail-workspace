import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:quail_trust/src/base45.dart';

/// The text that starts every handshake code (ADR 0075).
const String handshakePrefix = 'QHS:';

/// The format version, the first byte.
const int handshakeVersion = 1;

/// The second byte of a code showing the hash of its key.
const int offerType = 1;

/// The second byte of a code showing its key.
const int answerType = 2;

/// The second byte of a code showing its key and encrypted payload.
const int confirmType = 3;

/// The text of a handshake code of [type] carrying [body].
String handshakeCode(int type, List<int> body) =>
    '$handshakePrefix${base45Encode([handshakeVersion, type, ...body])}';

/// The type and body of a scanned handshake code, or null when [text] is
/// not one: 32 bytes for an offer or an answer, a key and at least a tag
/// for a confirm.
(int, List<int>)? readHandshake(String text) {
  final bytes = text.startsWith(handshakePrefix)
      ? base45Decode(text.substring(handshakePrefix.length))
      : null;
  if (bytes == null || bytes.length < 34 || bytes[0] != handshakeVersion) {
    return null;
  }
  final fits = switch (bytes[1]) {
    offerType || answerType => bytes.length == 34,
    confirmType => bytes.length >= 50,
    _ => false,
  };
  return fits ? (bytes[1], bytes.sublist(2)) : null;
}

/// The commitment to an X25519 public [key] that an offer shows.
Future<List<int>> commitTo(List<int> key) async =>
    (await Sha256().hash([...utf8.encode('quail-hs-v1'), ...key])).bytes;

/// Whether [a] and [b] hold the same bytes.
bool sameBytes(List<int> a, List<int> b) =>
    a.length == b.length &&
    [for (var i = 0; i < a.length; i++) a[i] == b[i]].every((s) => s);
